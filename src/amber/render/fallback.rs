//! Rendering of Bash code that has no native Amber equivalent as an Amber
//! command literal (`trust $ ... $`).
//!
//! The Bash code is kept as-is, except that every reference to a variable that
//! lives in Amber is replaced with `{nameof(alias)}`. Amber compiles variables
//! to differently named shell variables (e.g. `name` becomes `name_0`), so the
//! original names would point at nothing. Using `nameof` keeps all Bash
//! expansion semantics (quoting, word splitting, `${var:-default}`, ...) intact.

use std::cell::Cell;

use crate::bash::ast::*;

use super::context::RenderContext;
use super::syntax::is_identifier;

pub(super) fn command_literal_from_command(command: &Command, ctx: &RenderContext) -> String {
    record_shell_calls(command, ctx);
    command_literal(&ShellWriter::new(ctx).render_shell_command(command))
}

/// Renders a command as a statement. With `set -e` a failure ends the script.
pub(super) fn statement_from_command(command: &Command, ctx: &RenderContext) -> String {
    record_shell_calls(command, ctx);
    let body = ShellWriter::new(ctx).render_shell_command(command);
    let body = body.trim();
    // Amber stops the script when the statement fails, but a failing command
    // inside a loop, a group or a Bash function stops it too: enable `set -e`
    // for the duration of such shell code.
    let runs_several_commands = match command {
        Command::Simple(simple) => simple
            .words
            .first()
            .is_some_and(|name| ctx.is_forced_shell_function(name)),
        Command::Arithmetic(_) => false,
        _ => true,
    };
    if ctx.errexit() && runs_several_commands {
        let body = if body.starts_with('(') {
            format!("\\{{ {body}; }}")
        } else {
            body.to_string()
        };
        return ctx.handle_failure(&format!("$ set -e; {body}; set +e $"));
    }
    ctx.handle_failure(&format!("$ {body} $"))
}

/// Renders raw shell text (that could not be parsed) as a command literal.
pub(super) fn command_literal_from_shell(shell: &str, ctx: &RenderContext) -> String {
    record_shell_calls_in_text(shell, ctx);
    command_literal(&ShellWriter::new(ctx).rewrite_shell_text(shell))
}

/// Functions called from shell code must be available as Bash functions.
fn record_shell_calls(command: &Command, ctx: &RenderContext) {
    command.walk(&mut |inner| {
        if let Command::Simple(simple) = inner
            && let Some(name) = simple.words.iter().find(|word| {
                !matches!(word.as_str(), "!" | "command" | "builtin" | "time" | "exec")
            })
        {
            ctx.record_shell_call(name);
            // `trap handler EXIT` and `eval "f x"` run their arguments as code.
            if matches!(name.as_str(), "trap" | "eval") {
                for word in &simple.words[1..] {
                    record_shell_calls_in_text(word, ctx);
                }
            }
        }
        for word in inner.own_words() {
            if word.contains("$(")
                || word.contains('`')
                || word.contains("<(")
                || word.contains(">(")
            {
                record_shell_calls_in_text(word, ctx);
            }
        }
    });
}

fn record_shell_calls_in_text(text: &str, ctx: &RenderContext) {
    for word in text.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_')) {
        if is_identifier(word) {
            ctx.record_shell_call(word);
        }
    }
}

/// Writes Bash code as the body of an Amber command literal.
struct ShellWriter<'a> {
    ctx: &'a RenderContext,
    /// Set once a command has been written: from then on `$?` refers to a
    /// command of the same literal instead of the previous Amber statement.
    after_command: Cell<bool>,
    /// Depth of Bash function definitions being written.
    function_depth: Cell<usize>,
}

impl<'a> ShellWriter<'a> {
    fn new(ctx: &'a RenderContext) -> Self {
        Self {
            ctx,
            after_command: Cell::new(false),
            function_depth: Cell::new(0),
        }
    }

    fn render_shell_command(&self, command: &Command) -> String {
        let rendered = self.render_shell_command_inner(command);
        self.after_command.set(true);
        rendered
    }

    fn render_shell_command_inner(&self, command: &Command) -> String {
        match command {
            Command::Simple(simple) => {
                // `return` in shell code of an Amber function would leave the
                // generated Bash function behind Amber's back: such a
                // function has to be a Bash function.
                if simple.words.first().is_some_and(|word| word == "return")
                    && self.function_depth.get() == 0
                    && let Some(function) = self.ctx.current_function()
                {
                    self.ctx.record_shell_call(function);
                }
                self.render_simple_words(&simple.words)
            }
            Command::Background(inner) => format!("{} &", self.render_shell_command(inner)),
            Command::Arithmetic(arith) => format!(
                "(( {} ))",
                self.rewrite_arithmetic_expression(&arith.expression)
            ),
            Command::Connection(connection) => {
                let left = self.render_shell_command(&connection.left);
                let right = self.render_shell_command(&connection.right);
                let op = match connection.op {
                    Connector::Pipe => "|",
                    Connector::And => "&&",
                    Connector::Or => "||",
                };
                format!("{left} {op} {right}")
            }
            Command::If(if_cmd) => {
                let condition = self.render_shell_command(&if_cmd.condition);
                let then_body = self.render_shell_block(&if_cmd.then_body);
                match &if_cmd.else_body {
                    Some(else_body) => format!(
                        "if {condition}; then {then_body}; else {}; fi",
                        self.render_shell_block(else_body)
                    ),
                    None => format!("if {condition}; then {then_body}; fi"),
                }
            }
            Command::While(while_cmd) => {
                let keyword = if while_cmd.until { "until" } else { "while" };
                let condition = self.render_shell_command(&while_cmd.condition);
                let body = self.render_shell_block(&while_cmd.body);
                format!("{keyword} {condition}; do {body}; done")
            }
            Command::For(for_cmd) => {
                let items = for_cmd
                    .items
                    .iter()
                    .map(|word| self.rewrite_shell_text(word))
                    .collect::<Vec<String>>()
                    .join(" ");
                let body = self.render_shell_block(&for_cmd.body);
                let variable = self.rewrite_name(&for_cmd.variable);
                let keyword = if for_cmd.select { "select" } else { "for" };
                format!("{keyword} {variable} in {items}; do {body}; done")
            }
            Command::CStyleFor(for_cmd) => {
                let body = self.render_shell_block(&for_cmd.body);
                format!(
                    "for (( {}; {}; {} )); do {body}; done",
                    self.rewrite_arithmetic_expression(&for_cmd.init),
                    self.rewrite_arithmetic_expression(&for_cmd.condition),
                    self.rewrite_arithmetic_expression(&for_cmd.update),
                )
            }
            Command::Case(case_cmd) => {
                let clauses = case_cmd
                    .clauses
                    .iter()
                    .map(|clause| {
                        let patterns = clause
                            .patterns
                            .iter()
                            .map(|word| self.rewrite_shell_text(word))
                            .collect::<Vec<String>>()
                            .join("|");
                        let body = self.render_shell_block(&clause.body);
                        let suffix = match clause.terminator {
                            CaseClauseTerminator::Break | CaseClauseTerminator::End => ";;",
                            CaseClauseTerminator::Fallthrough => ";&",
                            CaseClauseTerminator::TestNext => ";;&",
                        };
                        if body.is_empty() {
                            format!("{patterns}) {suffix}")
                        } else {
                            format!("{patterns}) {body} {suffix}")
                        }
                    })
                    .collect::<Vec<String>>()
                    .join(" ");

                format!(
                    "case {} in {clauses} esac",
                    self.rewrite_shell_text(&case_cmd.word)
                )
            }
            Command::Function(function) => {
                // `$?` in the body is the status when the function is called.
                self.after_command.set(true);
                self.function_depth.set(self.function_depth.get() + 1);
                let body = self.render_shell_block(&function.body);
                self.function_depth.set(self.function_depth.get() - 1);
                format!("{}() \\{{ {body}; }}", function.name)
            }
            Command::Group(body) => format!("\\{{ {}; }}", self.render_shell_block(body)),
            Command::Subshell(body) => format!("( {} )", self.render_shell_block(body)),
            Command::Not(inner) => format!("! {}", self.render_shell_command(inner)),
            Command::Redirect(inner, redirections) => {
                let redirections = redirections
                    .iter()
                    .map(|word| self.rewrite_shell_text(word))
                    .collect::<Vec<String>>()
                    .join(" ");
                format!("{} {redirections}", self.render_shell_command(inner))
            }
        }
    }

    fn render_shell_block(&self, commands: &[Command]) -> String {
        let mut output = String::new();
        for (index, command) in commands.iter().enumerate() {
            let rendered = self.render_shell_command(command);
            if index > 0 {
                if output.trim_end().ends_with('&') {
                    output.push(' ');
                } else {
                    output.push_str("; ");
                }
            }
            output.push_str(&rendered);
        }
        if output.is_empty() {
            // An empty block is a syntax error in Bash.
            output.push(':');
        }
        output
    }

    fn render_simple_words(&self, words: &[String]) -> String {
        if words.first().is_some_and(|word| word == "let") {
            let mut rendered = vec!["let".to_string()];
            for word in &words[1..] {
                let (quote, inner) = match word.chars().next() {
                    Some(q @ ('"' | '\'')) if word.len() >= 2 && word.ends_with(q) => {
                        (q.to_string(), &word[1..word.len() - 1])
                    }
                    _ => (String::new(), word.as_str()),
                };
                rendered.push(format!(
                    "{quote}{}{quote}",
                    self.rewrite_arithmetic_expression(inner)
                ));
            }
            return rendered.join(" ");
        }

        // Operands of arithmetic comparisons in `[[ ]]` are arithmetic
        // expressions (`[[ n -eq 7 ]]` reads the variable `n`).
        if words.first().is_some_and(|word| word == "[[") {
            let is_arith_op = |word: &String| {
                matches!(word.as_str(), "-eq" | "-ne" | "-lt" | "-le" | "-gt" | "-ge")
            };
            return words
                .iter()
                .enumerate()
                .map(|(index, word)| {
                    let next_to_op = (index > 0 && is_arith_op(&words[index - 1]))
                        || words.get(index + 1).is_some_and(is_arith_op);
                    let bare = !word.contains(['"', '\'', '$', '`', '\\']);
                    // `[[ -v name ]]` and `[[ -v arr[i] ]]` name a variable.
                    if index > 0 && words[index - 1] == "-v" {
                        if is_identifier(word) {
                            return self.rewrite_name(word);
                        }
                        if let Some(element) = self.rewrite_element_reference(word) {
                            return element;
                        }
                    }
                    if next_to_op && bare {
                        self.rewrite_arithmetic_expression(word)
                    } else {
                        self.rewrite_shell_text(word)
                    }
                })
                .collect::<Vec<String>>()
                .join(" ");
        }

        let mut rendered = Vec::with_capacity(words.len());
        let mut command: Option<&str> = None;
        let mut printf_expects_name = false;
        // `name=value cmd` only sets the environment of `cmd`, under its own name.
        let is_env_prefix = words
            .iter()
            .any(|word| self.rewrite_assignment_word(word).is_none());

        for word in words {
            let Some(name) = command else {
                // Leading `name=value` words are assignments.
                if let Some(assignment) = self.rewrite_assignment_word(word) {
                    rendered.push(if is_env_prefix {
                        self.rewrite_shell_text(word)
                    } else {
                        assignment
                    });
                } else {
                    command = Some(word.as_str());
                    rendered.push(self.rewrite_shell_text(word));
                }
                continue;
            };

            if name == "printf" {
                if printf_expects_name {
                    printf_expects_name = false;
                    let unquoted = word.trim_matches('"');
                    let name = if unquoted.len() + 2 == word.len() && is_identifier(unquoted) {
                        format!("\"{}\"", self.rewrite_name(unquoted))
                    } else {
                        self.rewrite_element_reference(word)
                            .unwrap_or_else(|| self.rewrite_name(word))
                    };
                    rendered.push(name);
                } else {
                    printf_expects_name = word == "-v";
                    rendered.push(self.rewrite_shell_text(word));
                }
                continue;
            }

            if takes_variable_names(name) {
                if is_identifier(word) {
                    rendered.push(self.rewrite_name(word));
                    continue;
                }
                if let Some(element) = self.rewrite_element_reference(word) {
                    rendered.push(element);
                    continue;
                }
                if let Some(assignment) = self.rewrite_assignment_word(word) {
                    rendered.push(assignment);
                    continue;
                }
            }

            rendered.push(self.rewrite_shell_text(word));
        }

        rendered.join(" ")
    }

    /// Rewrites `name=value` / `name+=value` so that Amber variables are assigned
    /// through `nameof`.
    /// `arr[i]` / `'arr[i]'` as an argument naming an array element.
    fn rewrite_element_reference(&self, word: &str) -> Option<String> {
        let (quote, inner) = match word.chars().next() {
            Some(q @ ('"' | '\'')) if word.len() >= 2 && word.ends_with(q) => {
                (q.to_string(), &word[1..word.len() - 1])
            }
            _ => (String::new(), word),
        };
        let (name, index) = inner.strip_suffix(']')?.split_once('[')?;
        if !is_identifier(name) {
            return None;
        }
        Some(format!(
            "{quote}{}[{}]{quote}",
            self.rewrite_name(name),
            self.rewrite_subscript(name, index)
        ))
    }

    fn rewrite_assignment_word(&self, word: &str) -> Option<String> {
        // `arr[$((i+=1))]=x`: the assignment `=` follows the closing `]`.
        if let Some((name, rest)) = word.split_once('[')
            && is_identifier(name)
            && let Some(close) = matching_bracket(rest)
            && let after = &rest[close + 1..]
            && let Some((op, value)) = after
                .strip_prefix("+=")
                .map(|value| ("+=", value))
                .or_else(|| after.strip_prefix('=').map(|value| ("=", value)))
        {
            return Some(format!(
                "{}[{}]{op}{}",
                self.rewrite_name(name),
                self.rewrite_subscript(name, &rest[..close]),
                self.rewrite_shell_text(value)
            ));
        }
        if let Some((target, value)) = word.split_once('=')
            && let (target, op) = match target.strip_suffix('+') {
                Some(target) => (target, "+="),
                None => (target, "="),
            }
            && target.ends_with(']')
            && let Some((name, index)) = target[..target.len() - 1].split_once('[')
            && is_identifier(name)
        {
            return Some(format!(
                "{}[{}]{op}{}",
                self.rewrite_name(name),
                self.rewrite_subscript(name, index),
                self.rewrite_shell_text(value)
            ));
        }
        let eq = word.find('=')?;
        let (name, op) = if word[..eq].ends_with('+') {
            (&word[..eq - 1], "+=")
        } else {
            (&word[..eq], "=")
        };
        if !is_identifier(name) {
            return None;
        }
        let value = &word[eq + 1..];
        Some(format!(
            "{}{op}{}",
            self.rewrite_name(name),
            self.rewrite_shell_text(value)
        ))
    }

    fn rewrite_name(&self, name: &str) -> String {
        match self.ctx.resolve_var(name) {
            Some(alias) => nameof(&alias),
            None => escape_char_run(name),
        }
    }

    /// Rewrites arbitrary shell text: escapes characters that are special inside
    /// Amber command literals and replaces references to Amber variables.
    fn rewrite_shell_text(&self, text: &str) -> String {
        let chars: Vec<char> = text.chars().collect();
        let mut out = String::with_capacity(text.len());
        let mut i = 0usize;
        let mut in_single = false;
        let mut in_ansi_c = false;
        let mut in_double = false;
        // Open `$(...)` substitutions: nesting depth of parentheses and
        // whether a command already ran inside (then `$?` refers to it).
        let mut substitutions: Vec<(usize, bool)> = Vec::new();
        // Raw shell text with several commands (`f; echo $?`).
        let mut top_level_after_command = false;

        while i < chars.len() {
            let ch = chars[i];

            if in_ansi_c {
                // `$'...'`: a backslash escapes the next character.
                if ch == '\\' {
                    escape_char(ch, &mut out);
                    if let Some(&next) = chars.get(i + 1) {
                        escape_char(next, &mut out);
                    }
                    i += 2;
                    continue;
                }
                in_ansi_c = ch != '\'';
                escape_char(ch, &mut out);
                i += 1;
                continue;
            }

            if in_single {
                if ch == '\'' {
                    in_single = false;
                }
                // Amber reads `\'` as an escaped quote while tracking quotes in
                // command literals, so a backslash right before the closing
                // quote is written double-quoted.
                if ch == '\\' && chars.get(i + 1) == Some(&'\'') {
                    out.push_str("'\"\\\\\\\\\"'");
                    i += 1;
                    continue;
                }
                escape_char(ch, &mut out);
                i += 1;
                continue;
            }

            match ch {
                '\\' => {
                    escape_char(ch, &mut out);
                    if let Some(&next) = chars.get(i + 1) {
                        escape_char(next, &mut out);
                    }
                    i += 2;
                }
                '\'' if !in_double => {
                    if i > 0 && chars[i - 1] == '$' && (i < 2 || chars[i - 2] != '\\') {
                        in_ansi_c = true;
                    } else {
                        in_single = true;
                    }
                    out.push(ch);
                    i += 1;
                }
                '"' => {
                    in_double = !in_double;
                    out.push(ch);
                    i += 1;
                }
                '$' if chars.get(i + 1) == Some(&'(') && chars.get(i + 2) != Some(&'(') => {
                    substitutions.push((0, false));
                    out.push_str("\\$(");
                    i += 2;
                }
                '$' => {
                    let inside_after_command = match substitutions.last() {
                        Some(frame) => frame.1,
                        None => top_level_after_command,
                    };
                    let previous = self
                        .after_command
                        .replace(self.after_command.get() || inside_after_command);
                    i = self.rewrite_dollar(&chars, i, &mut out);
                    self.after_command.set(previous);
                }
                _ => {
                    if let Some(frame) = substitutions.last_mut() {
                        match ch {
                            '(' => frame.0 += 1,
                            ')' if frame.0 == 0 => {
                                substitutions.pop();
                            }
                            ')' => frame.0 -= 1,
                            ';' | '|' | '&' | '\n' => frame.1 = true,
                            _ => {}
                        }
                    } else if matches!(ch, ';' | '|' | '&' | '\n') && !in_double {
                        top_level_after_command = true;
                    }
                    escape_char(ch, &mut out);
                    i += 1;
                }
            }
        }

        out
    }

    /// Rewrites the expansion starting at `chars[start] == '$'` and returns the
    /// index right after it.
    fn rewrite_dollar(&self, chars: &[char], start: usize, out: &mut String) -> usize {
        let next = chars.get(start + 1).copied();

        // Amber resets `$?` after every statement; `status()` keeps the status
        // of the previous one. Inside the literal `$?` keeps its meaning.
        let status_length = match (next, chars.get(start + 2), chars.get(start + 3)) {
            (Some('?'), _, _) => Some(2),
            (Some('{'), Some('?'), Some('}')) => Some(4),
            _ => None,
        };
        if let Some(length) = status_length {
            if self.after_command.get() {
                out.push_str("\\$?");
            } else {
                out.push('{');
                out.push_str(self.ctx.status_expr());
                out.push('}');
            }
            return start + length;
        }

        match next {
            Some('{') => {
                let Some(close) = find_brace_close(chars, start + 2) else {
                    out.push_str("\\$");
                    return start + 1;
                };
                let inner: String = chars[start + 2..close].iter().collect();
                out.push_str("\\$\\{");
                out.push_str(&self.rewrite_parameter_expansion(&inner));
                out.push('}');
                close + 1
            }
            Some('(') if chars.get(start + 2) == Some(&'(') => {
                let Some(close) = find_arithmetic_close(chars, start + 3) else {
                    out.push_str("\\$");
                    return start + 1;
                };
                let inner: String = chars[start + 3..close].iter().collect();
                out.push_str("\\$((");
                out.push_str(&self.rewrite_arithmetic_expression(&inner));
                out.push_str("))");
                close + 2
            }
            Some(c) if c.is_ascii_alphabetic() || c == '_' => {
                let mut end = start + 2;
                while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_')
                {
                    end += 1;
                }
                let name: String = chars[start + 1..end].iter().collect();
                out.push_str("\\$");
                out.push_str(&self.rewrite_name(&name));
                end
            }
            _ => {
                out.push_str("\\$");
                start + 1
            }
        }
    }

    /// Rewrites the inside of `${...}`: the leading variable name (optionally
    /// preceded by `#` or `!`) and any nested expansions.
    fn rewrite_parameter_expansion(&self, inner: &str) -> String {
        let (prefix, rest) = match inner.chars().next() {
            Some(c @ ('#' | '!')) if inner.len() > 1 => (c.to_string(), &inner[1..]),
            _ => (String::new(), inner),
        };
        let name_end = rest
            .char_indices()
            .find(|(_, c)| !(c.is_ascii_alphanumeric() || *c == '_'))
            .map(|(index, _)| index)
            .unwrap_or(rest.len());
        let name = &rest[..name_end];
        let tail = &rest[name_end..];

        let mut out = escape_char_run(&prefix);
        if is_identifier(name) {
            out.push_str(&self.rewrite_name(name));
        } else {
            out.push_str(&escape_char_run(name));
        }

        // Array subscripts are arithmetic: `${arr[i]}` reads the variable `i`.
        let mut tail = tail;
        if let Some(subscript) = tail.strip_prefix('[')
            && let Some(close) = matching_bracket(subscript)
        {
            let index = &subscript[..close];
            out.push('[');
            if index == "@" || index == "*" {
                out.push_str(index);
            } else {
                out.push_str(&self.rewrite_subscript(name, index));
            }
            out.push(']');
            tail = &subscript[close + 1..];
        }

        // Substring offsets and lengths are arithmetic: `${s:n:2}`.
        if let Some(range) = tail.strip_prefix(':')
            && !range.starts_with(['-', '=', '+', '?'])
            && prefix.is_empty()
        {
            out.push(':');
            out.push_str(
                &range
                    .split(':')
                    .map(|part| self.rewrite_arithmetic_expression(part))
                    .collect::<Vec<String>>()
                    .join(":"),
            );
            return out;
        }
        out.push_str(&self.rewrite_shell_text(tail));
        out
    }

    /// Subscripts of indexed arrays are arithmetic; keys of associative
    /// arrays are plain words.
    fn rewrite_subscript(&self, array: &str, index: &str) -> String {
        if self.ctx.type_info().is_associative(array) {
            self.rewrite_shell_text(index)
        } else {
            self.rewrite_arithmetic_expression(index)
        }
    }

    /// Rewrites an arithmetic expression: bare identifiers and `$name`
    /// references to Amber variables become `nameof` references.
    fn rewrite_arithmetic_expression(&self, expression: &str) -> String {
        let chars: Vec<char> = expression.chars().collect();
        let mut out = String::new();
        let mut i = 0usize;

        while i < chars.len() {
            let ch = chars[i];
            // A command substitution inside arithmetic is shell code.
            if ch == '$' && chars.get(i + 1) == Some(&'(') && chars.get(i + 2) != Some(&'(') {
                let mut depth = 0usize;
                let mut close = None;
                for (offset, &inner) in chars[i + 1..].iter().enumerate() {
                    match inner {
                        '(' => depth += 1,
                        ')' => {
                            depth -= 1;
                            if depth == 0 {
                                close = Some(i + 1 + offset);
                                break;
                            }
                        }
                        _ => {}
                    }
                }
                if let Some(close) = close {
                    let text: String = chars[i..=close].iter().collect();
                    out.push_str(&self.rewrite_shell_text(&text));
                    i = close + 1;
                    continue;
                }
            }
            if ch == '$' {
                i = self.rewrite_dollar(&chars, i, &mut out);
                continue;
            }
            if ch.is_ascii_alphabetic() || ch == '_' {
                let mut end = i + 1;
                while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_')
                {
                    end += 1;
                }
                let name: String = chars[i..end].iter().collect();
                out.push_str(&self.rewrite_name(&name));
                i = end;
                continue;
            }
            escape_char(ch, &mut out);
            i += 1;
        }

        out
    }
}

/// Index of the `]` closing a subscript (`arr[arr[0] + 1]`).
fn matching_bracket(text: &str) -> Option<usize> {
    let mut depth = 0usize;
    for (index, ch) in text.char_indices() {
        match ch {
            '[' => depth += 1,
            ']' if depth == 0 => return Some(index),
            ']' => depth -= 1,
            _ => {}
        }
    }
    None
}

fn command_literal(body: &str) -> String {
    let body = body.trim();
    // Amber captures output with `$(...)`; a leading subshell would turn it
    // into `$((...`, an arithmetic expansion.
    if body.starts_with('(') {
        let separator = if body.ends_with('&') { "" } else { ";" };
        return format!("trust $ \\{{ {body}{separator} }} $");
    }
    format!("trust $ {body} $")
}

/// Commands whose arguments name variables (and not their values).
fn takes_variable_names(command: &str) -> bool {
    matches!(
        command,
        "read"
            | "unset"
            | "export"
            | "declare"
            | "typeset"
            | "local"
            | "readonly"
            | "mapfile"
            | "readarray"
    )
}

fn nameof(alias: &str) -> String {
    format!("{{nameof({alias})}}")
}

fn escape_char(ch: char, out: &mut String) {
    match ch {
        '\\' => out.push_str("\\\\"),
        '$' => out.push_str("\\$"),
        '{' => out.push_str("\\{"),
        _ => out.push(ch),
    }
}

fn escape_char_run(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for ch in text.chars() {
        escape_char(ch, &mut out);
    }
    out
}

fn find_brace_close(chars: &[char], from: usize) -> Option<usize> {
    let mut depth = 1usize;
    let mut i = from;
    while i < chars.len() {
        match chars[i] {
            '\\' => i += 1,
            '{' => depth += 1,
            '}' => {
                depth -= 1;
                if depth == 0 {
                    return Some(i);
                }
            }
            _ => {}
        }
        i += 1;
    }
    None
}

fn find_arithmetic_close(chars: &[char], from: usize) -> Option<usize> {
    let mut depth = 0usize;
    let mut i = from;
    while i + 1 < chars.len() {
        match chars[i] {
            '(' => depth += 1,
            ')' if depth > 0 => depth -= 1,
            ')' if chars[i + 1] == ')' => return Some(i),
            _ => {}
        }
        i += 1;
    }
    None
}
