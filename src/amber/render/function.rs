use std::collections::{HashMap, HashSet};

use crate::bash::ast::*;

use crate::amber::fragments::{
    BlockFragment, FragmentKind, FragmentRenderable, FunctionFragment, RawFragment,
};

use super::analysis::{assigned_names, referenced_names};
use super::context::{
    FunctionRenderMode, FunctionSig, FunctionTypeHint, RenderContext, TypeCommentReturnContract,
    VarType,
};
use super::fallback::command_literal_from_command;
use super::syntax::{
    detect_function_traits, is_double_quoted, is_identifier, is_reserved_keyword,
    normalize_identifier, sanitize_function_name,
};
use super::types::FunctionShapes;

/// Decides which functions return their output as a value.
///
/// Amber cannot capture what an Amber function prints, so a function whose
/// output is captured with `$(name ...)` is translated into a function that
/// returns the text instead. This is only possible when the output is produced
/// by `echo` statements in tail position (or right before `return`).
pub(super) struct EchoReturnShapes {
    captured: HashSet<String>,
}

impl EchoReturnShapes {
    pub(super) fn new(program: &Program) -> Self {
        let mut captured = HashSet::new();
        for command in &program.statements {
            command.walk(&mut |inner| {
                for word in inner.own_words() {
                    collect_captured_calls(word, &mut captured);
                }
            });
        }
        Self { captured }
    }
}

impl FunctionShapes for EchoReturnShapes {
    fn echo_return_words(&self, function: &FunctionDef) -> Option<Vec<String>> {
        if !self.captured.contains(&function.name) {
            return None;
        }
        let mut words = Vec::new();
        collect_tail_echo_words(&function.body, true, &mut words).then_some(words)
    }
}

/// Collects names of commands invoked as `$(name ...)`.
/// Over-approximates by collecting every identifier-like word inside the
/// substitution: a function that is converted needlessly still behaves the
/// same, since its plain calls become `echo(name(...))`.
fn collect_captured_calls(word: &str, out: &mut HashSet<String>) {
    let mut rest = word;
    while let Some(start) = rest.find("$(") {
        let after = &rest[start + 2..];
        let end = matching_paren(after).unwrap_or(after.len());
        for name in after[..end].split(|c: char| {
            c.is_whitespace() || matches!(c, ')' | '(' | ';' | '|' | '&' | '`' | '"' | '\'')
        }) {
            if is_identifier(name) {
                out.insert(name.to_string());
            }
        }
        rest = after;
    }
}

fn matching_paren(text: &str) -> Option<usize> {
    let mut depth = 1usize;
    for (index, ch) in text.char_indices() {
        match ch {
            '(' => depth += 1,
            ')' => {
                depth -= 1;
                if depth == 0 {
                    return Some(index);
                }
            }
            _ => {}
        }
    }
    None
}

/// Checks that every statement producing output is an `echo` with at most one
/// argument in tail position, and collects the echoed words.
fn collect_tail_echo_words(commands: &[Command], is_tail: bool, out: &mut Vec<String>) -> bool {
    for (index, command) in commands.iter().enumerate() {
        let is_last = index + 1 == commands.len();
        let followed_by_return = commands.get(index + 1).is_some_and(is_plain_return);
        let in_tail = (is_tail && is_last) || followed_by_return;

        match command {
            Command::Simple(simple) => {
                let Some(first) = simple.words.first() else {
                    continue;
                };
                if stdout_redirected(&simple.words) {
                    continue;
                }
                if first == "echo" {
                    if !in_tail || simple.words.len() > 2 {
                        return false;
                    }
                    out.push(simple.words.get(1).cloned().unwrap_or_default());
                    continue;
                }
                if first == "return" {
                    if !is_plain_return(command) {
                        return false;
                    }
                    continue;
                }
                let is_assignment = first
                    .split_once('=')
                    .is_some_and(|(name, _)| is_identifier(name.trim_end_matches('+')));
                let is_silent = SILENT_COMMANDS.contains(&first.as_str())
                    || (first == "printf" && simple.words.get(1).is_some_and(|arg| arg == "-v"));
                if !is_assignment && !is_silent {
                    return false;
                }
            }
            Command::Connection(connection) => {
                if connection.op == Connector::Pipe
                    || !is_test_command(&connection.left)
                    || !collect_tail_echo_words(
                        std::slice::from_ref(connection.right.as_ref()),
                        false,
                        out,
                    )
                {
                    return false;
                }
            }
            Command::Arithmetic(_) => {}
            Command::If(if_cmd) => {
                // The condition runs before any output; only its exit status matters.
                if !collect_tail_echo_words(&if_cmd.then_body, in_tail, out) {
                    return false;
                }
                match &if_cmd.else_body {
                    Some(body) => {
                        if !collect_tail_echo_words(body, in_tail, out) {
                            return false;
                        }
                    }
                    None if in_tail && is_last => out.push(String::new()),
                    None => {}
                }
            }
            Command::Case(case_cmd) => {
                for clause in &case_cmd.clauses {
                    if !collect_tail_echo_words(&clause.body, in_tail, out) {
                        return false;
                    }
                }
                if in_tail && is_last {
                    out.push(String::new());
                }
            }
            Command::While(while_cmd) => {
                if !collect_tail_echo_words(&while_cmd.body, false, out) {
                    return false;
                }
            }
            Command::For(for_cmd) => {
                if !collect_tail_echo_words(&for_cmd.body, false, out) {
                    return false;
                }
            }
            Command::CStyleFor(for_cmd) => {
                if !collect_tail_echo_words(&for_cmd.body, false, out) {
                    return false;
                }
            }
            _ => return false,
        }
    }
    if is_tail && commands.is_empty() {
        out.push(String::new());
    }
    true
}

/// Commands that do not write to standard output.
const SILENT_COMMANDS: &[&str] = &[
    ":", "true", "false", "[", "[[", "test", "local", "declare", "typeset", "readonly", "export",
    "unset", "shift", "set", "read", "cd", "mkdir", "rm", "touch", "cp", "mv", "sleep", "let",
];

fn stdout_redirected(words: &[String]) -> bool {
    words.iter().any(|word| {
        matches!(word.as_str(), ">&2" | "1>&2")
            || word.starts_with(">/dev/null")
            || word.starts_with("1>/dev/null")
            || word.starts_with("&>")
    })
}

fn is_test_command(command: &Command) -> bool {
    match command {
        Command::Simple(simple) => simple
            .words
            .first()
            .is_some_and(|word| matches!(word.as_str(), "[" | "[[" | "test" | "true" | "false")),
        Command::Arithmetic(_) => true,
        Command::Connection(connection) => {
            connection.op != Connector::Pipe
                && is_test_command(&connection.left)
                && is_test_command(&connection.right)
        }
        _ => false,
    }
}

fn is_plain_return(command: &Command) -> bool {
    matches!(command, Command::Simple(simple)
        if simple.words.first().is_some_and(|word| word == "return")
            && (simple.words.len() == 1 || (simple.words.len() == 2 && simple.words[1] == "0")))
}

pub(super) fn preregister_function_signatures(commands: &[Command], ctx: &mut RenderContext) {
    for (index, command) in commands.iter().enumerate() {
        let Command::Function(function) = command else {
            continue;
        };

        let amber_name = sanitize_function_name(&function.name);
        let traits = detect_function_traits(&function.body);
        let arity = traits.arity;
        let positional_bindings = infer_positional_bindings_prefix(&function.body, arity);
        let function_body = &function.body[positional_bindings.len()..];
        let hint = ctx.next_function_hint(&function.name);

        let param_types = (1..=arity)
            .map(|index| ctx.type_info().param(&function.name, index))
            .collect();
        let echo_return = ctx.type_info().function_return(&function.name);

        let mut sig = FunctionSig {
            amber_name,
            arity,
            returns_value: echo_return.is_some(),
            render_mode: if traits.is_variadic {
                FunctionRenderMode::ShallowFallback
            } else {
                FunctionRenderMode::Native
            },
            typed_signature: None,
            global_vars: Vec::new(),
            param_types,
            echo_return,
            failable: echo_return.is_none() && returns_failure(function_body),
            status_known: last_status_known(function_body),
        };

        if ctx.is_forced_shell_function(&function.name) {
            // Called from shell code: keep it a Bash function.
            make_shell_function(&mut sig, &function.body, ctx);
            ctx.register_function(&function.name, sig);
            continue;
        }

        if let Some(hint) = hint.as_ref()
            && let FunctionTypeHint::Typed(type_signature) = &hint.type_hint
            && type_signature.params.len() == arity
        {
            let usable = match &type_signature.return_contract {
                TypeCommentReturnContract::TypedVariable { variable_name, .. } => {
                    function_contains_assignment_target(function_body, variable_name)
                }
                TypeCommentReturnContract::Null => true,
            };
            if usable {
                sig.param_types = type_signature
                    .params
                    .iter()
                    .map(|param| parse_type_name(&param.type_name))
                    .collect();
                sig.returns_value = matches!(
                    type_signature.return_contract,
                    TypeCommentReturnContract::TypedVariable { .. }
                );
                sig.echo_return = None;
                sig.failable = false;
                sig.typed_signature = Some(type_signature.clone());
                ctx.register_function(&function.name, sig);
                continue;
            }
        }

        if sig.echo_return.is_none()
            && function_captures_self_call_value(function_body, &function.name)
        {
            make_shell_function(&mut sig, &function.body, ctx);
            let line = hint.as_ref().map(|item| item.function_line).unwrap_or(0);
            let location = if line > 0 {
                format!(" at line {line}")
            } else {
                String::new()
            };
            ctx.warn(
                &format!(
                    "Function '{}'{location} is unsupported without explicit type comment. Falling back to trust literal.",
                    function.name
                ),
                Some("function captures the output of a recursive call that cannot be turned into a return value"),
            );
            ctx.register_function(&function.name, sig);
            continue;
        }

        // Variables assigned by the function and used after its definition
        // must be declared before it, so that the function updates them.
        let binding_names: HashSet<&str> = positional_bindings
            .iter()
            .map(|(name, _)| name.as_str())
            .collect();
        let later = referenced_names(&commands[index + 1..]);
        let locals = local_names(function_body);
        sig.global_vars = assigned_names(function_body)
            .into_iter()
            .filter(|name| !binding_names.contains(name.as_str()) && !locals.contains(name))
            .filter(|name| later.contains(name))
            .filter_map(|name| ctx.inferred_type(&name).map(|ty| (name, ty)))
            .collect();

        ctx.register_function(&function.name, sig);
    }
}

/// Turns the signature into one of a function defined in Bash. Variables the
/// function uses must exist (as Amber variables) before its definition, so
/// that `nameof` can refer to them.
fn make_shell_function(sig: &mut FunctionSig, body: &[Command], ctx: &RenderContext) {
    sig.render_mode = FunctionRenderMode::FullFallback;
    sig.echo_return = None;
    sig.failable = false;
    sig.returns_value = false;
    sig.typed_signature = None;

    let locals = local_names(body);
    let mut names = assigned_names(body);
    let mut referenced: Vec<String> = referenced_names(body).into_iter().collect();
    referenced.sort();
    for name in referenced {
        if !names.contains(&name) {
            names.push(name);
        }
    }
    // A `local` that shadows a variable other code uses must shadow the
    // Amber variable of the same name, so it is declared beforehand too.
    let shadowed: HashSet<String> = locals
        .iter()
        .filter(|name| ctx.type_info().is_dynamically_scoped(name))
        .cloned()
        .collect();
    for name in &shadowed {
        if !names.contains(name) {
            names.push(name.clone());
        }
    }
    sig.global_vars = names
        .into_iter()
        .filter(|name| {
            (!locals.contains(name) || shadowed.contains(name))
                && ctx.type_info().var(name).is_some()
        })
        .filter_map(|name| ctx.inferred_type(&name).map(|ty| (name, ty)))
        .collect();
}

/// True when the function returns a status that may be non-zero.
fn returns_failure(commands: &[Command]) -> bool {
    let mut found = false;
    for command in commands {
        visit_function_scope(command, &mut |inner| {
            if let Command::Simple(simple) = inner
                && let [first, code] = simple.words.as_slice()
                && first == "return"
                && code != "0"
            {
                found = true;
            }
        });
    }
    found
}

/// Visits commands of the function itself, without nested function bodies.
fn visit_function_scope(command: &Command, visit: &mut dyn FnMut(&Command)) {
    if matches!(command, Command::Function(_)) {
        return;
    }
    visit(command);
    for child in command.children() {
        visit_function_scope(child, visit);
    }
}

/// True when the function ends with a statement whose status is known, so
/// the status of a call only depends on its `return` statements.
fn last_status_known(commands: &[Command]) -> bool {
    match commands.last() {
        None => true,
        Some(Command::Simple(simple)) => simple.words.first().is_some_and(|first| {
            matches!(
                first.as_str(),
                "return" | "echo" | "printf" | ":" | "true" | "exit" | "local"
            ) || first
                .split_once('=')
                .is_some_and(|(name, _)| is_identifier(name))
        }),
        Some(Command::If(if_cmd)) => {
            last_status_known(&if_cmd.then_body)
                && if_cmd
                    .else_body
                    .as_ref()
                    .is_none_or(|body| last_status_known(body))
        }
        Some(Command::Case(case_cmd)) => case_cmd
            .clauses
            .iter()
            .all(|clause| last_status_known(&clause.body)),
        Some(Command::For(_) | Command::CStyleFor(_) | Command::While(_)) => true,
        _ => false,
    }
}

/// Amber only allows functions in the global scope. Functions defined in
/// blocks or other functions stay Bash functions defined at the same place,
/// so they exist only once the definition has run. When a script reads
/// `FUNCNAME`, every function stays a Bash function (Amber renames them).
pub(super) fn nested_functions(program: &Program) -> HashSet<String> {
    let mut counts: HashMap<String, usize> = HashMap::new();
    let mut nested = HashSet::new();
    let mut uses_funcname = false;
    for statement in &program.statements {
        statement.walk(&mut |command| {
            // `FUNCNAME` and function listings (`compgen -A function`,
            // `declare -F`) see Amber's names of functions.
            let words = command.own_words();
            let lists_functions = (words.first() == Some(&"compgen")
                && words.contains(&"function"))
                || words.iter().any(|word| {
                    (word.contains("compgen") && word.contains("function"))
                        || word.contains("declare -F")
                        || word.contains("typeset -F")
                })
                || matches!(words.as_slice(), [first, flag]
                if matches!(*first, "declare" | "typeset") && matches!(*flag, "-F" | "-f"));
            if lists_functions || words.iter().any(|word| word.contains("FUNCNAME")) {
                uses_funcname = true;
            }
            if let Command::Function(function) = command {
                *counts.entry(function.name.clone()).or_default() += 1;
            }
        });
        let inner: Vec<&Command> = match statement {
            Command::Function(function) => function.body.iter().collect(),
            other => vec![other],
        };
        for command in inner {
            command.walk(&mut |command| {
                if let Command::Function(function) = command {
                    nested.insert(function.name.clone());
                }
            });
        }
    }
    if uses_funcname {
        return counts.into_keys().collect();
    }
    // `set -- a b` replaces the parameters, which Amber functions take by name.
    for statement in &program.statements {
        statement.walk(&mut |command| {
            if let Command::Function(function) = command {
                let mut sets_parameters = false;
                for inner in &function.body {
                    visit_function_scope(inner, &mut |command| {
                        if let Command::Simple(simple) = command
                            && simple.words.first().is_some_and(|word| word == "set")
                            && simple.words[1..]
                                .iter()
                                .any(|word| word == "--" || !word.starts_with(['-', '+']))
                        {
                            sets_parameters = true;
                        }
                    });
                }
                if sets_parameters {
                    nested.insert(function.name.clone());
                }
            }
        });
    }
    // A function defined twice is redefined at runtime.
    nested.extend(
        counts
            .into_iter()
            .filter(|(_, count)| *count > 1)
            .map(|(name, _)| name),
    );
    nested
}

/// Functions whose name appears as a plain word (`retry f`, `type f`,
/// `fn=f; "$fn"`) may be called by name from shell code, so they are kept as
/// Bash functions.
pub(super) fn functions_named_in_words(program: &Program) -> HashSet<String> {
    let mut names: HashSet<String> = HashSet::new();
    for statement in &program.statements {
        statement.walk(&mut |command| {
            if let Command::Function(function) = command {
                names.insert(function.name.clone());
            }
        });
    }
    let mut result = HashSet::new();
    // `"greet_$lang"` or `"${p}_add"` may name any function with that
    // prefix and suffix.
    let match_dynamic = |word: &str, result: &mut HashSet<String>| {
        let Some((prefix, suffix)) = dynamic_name_parts(word) else {
            return;
        };
        for name in &names {
            if name.len() > prefix.len() + suffix.len()
                && name.starts_with(&prefix)
                && name.ends_with(&suffix)
            {
                result.insert(name.clone());
            }
        }
    };
    for statement in &program.statements {
        statement.walk(&mut |command| {
            // `for t in f g; do $t; done`
            if let Command::For(for_cmd) = command {
                for item in &for_cmd.items {
                    let item = item.trim_matches(|c| c == '"' || c == '\'');
                    if names.contains(item) {
                        result.insert(item.to_string());
                    }
                }
            }
            let Command::Simple(simple) = command else {
                return;
            };
            let unquote = |word: &str| word.trim_matches(|c| c == '"' || c == '\'').to_string();
            let mut words = simple
                .words
                .iter()
                .skip_while(|word| matches!(word.as_str(), "!" | "time"));
            let mut command_name = None::<String>;
            for word in words.by_ref() {
                // `fn=f` and `local fn=f` store a function name.
                if let Some((_, value)) = word.split_once('=') {
                    // Array literals too: `handlers=([add]=do_add do_show)`.
                    let items = match value.strip_prefix('(').and_then(|v| v.strip_suffix(')')) {
                        Some(inner) => inner.split_whitespace().collect(),
                        None => vec![value],
                    };
                    for item in items {
                        let item = item.split_once("]=").map(|(_, v)| v).unwrap_or(item);
                        let item = unquote(item);
                        if names.contains(&item) {
                            result.insert(item);
                        }
                    }
                    if command_name.is_none() {
                        continue;
                    }
                }
                if command_name.is_none() {
                    match_dynamic(word, &mut result);
                    command_name = Some(word.clone());
                    continue;
                }
            }
            let Some(command_name) = command_name else {
                return;
            };
            let runs_arguments = names.contains(&command_name)
                || matches!(
                    command_name.as_str(),
                    "type"
                        | "export"
                        | "command"
                        | "declare"
                        | "typeset"
                        | "trap"
                        | "eval"
                        | "exec"
                        | "builtin"
                );
            if runs_arguments {
                for word in &simple.words[1..] {
                    let value = unquote(word);
                    if value != command_name && names.contains(&value) {
                        result.insert(value);
                    }
                    match_dynamic(word, &mut result);
                }
            }
        });
    }
    result
}

/// Literal prefix and suffix around the expansions of a word that builds a
/// command name at runtime (`"cmd_$1"` → (`cmd_`, ``)). `None` for literal
/// words and for words made of a single expansion.
fn dynamic_name_parts(word: &str) -> Option<(String, String)> {
    let unquoted: String = word.chars().filter(|c| !matches!(c, '"' | '\'')).collect();
    let start = unquoted.find('$')?;
    let prefix = unquoted[..start].to_string();
    let rest = &unquoted[start..];
    let suffix_start = if rest.starts_with("${") {
        rest.rfind('}').map(|end| end + 1)?
    } else {
        rest.rfind('$').map(|index| {
            index
                + 1
                + rest[index + 1..]
                    .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
                    .unwrap_or(rest.len() - index - 1)
        })?
    };
    let suffix = rest[suffix_start..].to_string();
    let is_name = |text: &str| text.chars().all(|c| c.is_ascii_alphanumeric() || c == '_');
    if (prefix.is_empty() && suffix.is_empty()) || !is_name(&prefix) || !is_name(&suffix) {
        return None;
    }
    Some((prefix, suffix))
}

/// Bash `local` variables are dynamically scoped: a function called while
/// `local x` is active sees (and changes) that `x` instead of the global one.
/// Amber variables are lexically scoped, so a function declaring `local x`
/// that (transitively) calls a function using a free `x` keeps both as Bash
/// functions.
/// Returns the functions and the shadowed variable names.
pub(super) fn dynamic_scope_functions(program: &Program) -> (HashSet<String>, HashSet<String>) {
    let mut functions: Vec<FunctionDef> = Vec::new();
    for statement in &program.statements {
        statement.walk(&mut |command| {
            if let Command::Function(function) = command {
                functions.push(function.clone());
            }
        });
    }
    let names: HashSet<&str> = functions.iter().map(|f| f.name.as_str()).collect();

    let mut calls: HashMap<&str, HashSet<String>> = HashMap::new();
    let mut free: HashMap<&str, HashSet<String>> = HashMap::new();
    let mut locals: HashMap<&str, HashSet<String>> = HashMap::new();
    for function in &functions {
        let mut called = HashSet::new();
        for command in &function.body {
            visit_function_scope(command, &mut |inner| {
                if let Command::Simple(simple) = inner
                    && let Some(first) = simple.words.first()
                    && names.contains(first.as_str())
                {
                    called.insert(first.clone());
                }
            });
        }
        let own_locals = local_names(&function.body);
        let mut used: HashSet<String> = referenced_names(&function.body);
        used.extend(assigned_names(&function.body));
        used.retain(|name| !own_locals.contains(name));
        calls.insert(&function.name, called);
        free.insert(&function.name, used);
        locals.insert(&function.name, own_locals);
    }

    let mut result = HashSet::new();
    let mut shadowed = HashSet::new();
    for function in &functions {
        let own_locals = &locals[function.name.as_str()];
        if own_locals.is_empty() {
            continue;
        }
        // Functions reachable through calls.
        let mut stack: Vec<String> = calls[function.name.as_str()].iter().cloned().collect();
        let mut seen: HashSet<String> = HashSet::new();
        while let Some(callee) = stack.pop() {
            if callee == function.name || !seen.insert(callee.clone()) {
                continue;
            }
            let shared: Vec<&String> = free[callee.as_str()]
                .iter()
                .filter(|name| own_locals.contains(*name))
                .collect();
            if !shared.is_empty() {
                result.insert(function.name.clone());
                result.insert(callee.clone());
                shadowed.extend(shared.into_iter().cloned());
            }
            stack.extend(calls[callee.as_str()].iter().cloned());
        }
    }
    (result, shadowed)
}

fn local_names(commands: &[Command]) -> HashSet<String> {
    let mut names = HashSet::new();
    for command in commands {
        command.walk(&mut |inner| {
            if let Command::Simple(simple) = inner
                && simple.words.first().is_some_and(|word| word == "local")
            {
                for word in &simple.words[1..] {
                    let name = word.split_once('=').map(|(name, _)| name).unwrap_or(word);
                    names.insert(name.to_string());
                }
            }
        });
    }
    names
}

fn parse_type_name(type_name: &str) -> VarType {
    match type_name.trim() {
        "Int" => VarType::Int,
        "[Int]" => VarType::IntArray,
        "[Text]" => VarType::TextArray,
        _ => VarType::Text,
    }
}

pub(super) fn render_function(
    function: &FunctionDef,
    ctx: &mut RenderContext,
    render_commands: fn(&[Command], &mut RenderContext, bool) -> Vec<FragmentKind>,
) -> FragmentKind {
    let Some(sig) = ctx.resolve_function(&function.name).cloned() else {
        return RawFragment {
            value: command_literal_from_command(&Command::Function(function.clone()), ctx),
        }
        .to_frag();
    };
    if sig.render_mode == FunctionRenderMode::FullFallback {
        return RawFragment {
            value: command_literal_from_command(&Command::Function(function.clone()), ctx),
        }
        .to_frag();
    }

    let positional_bindings = infer_positional_bindings_prefix(&function.body, sig.arity);
    let mut params = build_function_params(sig.arity, &positional_bindings);
    let mut param_types = sig.param_types.clone();
    let mut return_type = None::<String>;
    let mut return_var_name = None::<String>;
    let mut return_tail = false;

    if let Some(type_comment) = sig.typed_signature.as_ref() {
        let mut comment_names = Vec::new();
        for (index, param) in type_comment.params.iter().enumerate() {
            let name = if let Some(n) = &param.name {
                sanitize_param_name(n)
            } else {
                positional_bindings
                    .iter()
                    .find(|(_, idx)| *idx == index + 1)
                    .map(|(name, _)| sanitize_param_name(name))
                    .unwrap_or_else(|| format!("arg{}", index + 1))
            };
            push_unique_param_name(&mut comment_names, name);
        }
        params = comment_names;
        param_types = type_comment
            .params
            .iter()
            .map(|param| parse_type_name(&param.type_name))
            .collect();
        if let TypeCommentReturnContract::TypedVariable {
            type_name,
            variable_name,
        } = &type_comment.return_contract
        {
            return_type = Some(type_name.clone());
            return_var_name = Some(variable_name.clone());
            return_tail = true;
        }
    } else if let Some(ty) = sig.echo_return {
        return_type = Some(ty.amber_name().to_string());
        return_tail = true;
    } else if sig.failable {
        return_type = Some("Null?".to_string());
    }

    let rendered_params = params
        .iter()
        .zip(&param_types)
        .map(|(name, ty)| format!("{name}: {}", ty.amber_name()))
        .collect::<Vec<String>>();

    let function_body = &function.body[positional_bindings.len()..];

    let mut fn_ctx = ctx.with_child_scope();
    // References after the definition are handled through `global_vars`.
    fn_ctx.set_outer_refs(std::rc::Rc::new(HashSet::new()));
    fn_ctx.set_echo_return(sig.echo_return);
    fn_ctx.set_function_failable(Some(sig.failable));
    fn_ctx.set_current_function(Some(function.name.clone()));
    if let Some(return_var_name) = &return_var_name {
        fn_ctx.push_return_var(return_var_name);
    }
    for (name, ty) in params.iter().zip(&param_types) {
        fn_ctx.set_alias_type(name, *ty);
    }
    fn_ctx.push_positional_scope_with_names(&params);
    for (raw_name, index) in &positional_bindings {
        if let Some(alias) = params.get(index.saturating_sub(1)) {
            fn_ctx.bind_var_alias(raw_name, alias);
        }
    }
    let mut statements = render_commands(function_body, &mut fn_ctx, return_tail);
    if sig.echo_return.is_some() && !ends_with_return(&statements) {
        let empty = match sig.echo_return {
            Some(VarType::Int) => "0",
            _ => "\"\"",
        };
        statements.push(
            RawFragment {
                value: format!("return {empty}"),
            }
            .to_frag(),
        );
    }
    let body = BlockFragment::new(statements, true);
    ctx.merge_from_child(fn_ctx);

    FunctionFragment {
        name: sig.amber_name.clone(),
        params: rendered_params,
        return_type,
        body,
    }
    .to_frag()
}

fn ends_with_return(statements: &[FragmentKind]) -> bool {
    match statements.last() {
        Some(FragmentKind::Raw(raw)) => raw.value.trim_start().starts_with("return"),
        Some(FragmentKind::Block(block)) => ends_with_return(&block.statements),
        Some(FragmentKind::If(if_frag)) => {
            if_frag
                .else_body
                .as_ref()
                .is_some_and(|body| ends_with_return(&body.statements))
                && ends_with_return(&if_frag.then_body.statements)
        }
        Some(FragmentKind::IfChain(chain)) => {
            chain
                .else_body
                .as_ref()
                .is_some_and(|body| ends_with_return(&body.statements))
                && chain
                    .branches
                    .iter()
                    .all(|branch| ends_with_return(&branch.body.statements))
        }
        _ => false,
    }
}

pub(super) fn infer_positional_bindings_prefix(
    commands: &[Command],
    arity: usize,
) -> Vec<(String, usize)> {
    let mut bindings: Vec<(String, usize)> = Vec::new();
    for command in commands {
        let Some((raw_name, index)) = parse_positional_binding(command) else {
            break;
        };
        // `local IFS="$1"` changes shell behaviour and must stay a variable.
        if index == 0
            || index > arity
            || super::types::is_special_shell_variable(&raw_name)
            || bindings
                .iter()
                .any(|(name, idx)| *name == raw_name || *idx == index)
        {
            break;
        }
        bindings.push((raw_name, index));
    }

    // A parameter cannot be reassigned in Amber: keep bindings that are
    // modified later as regular variables.
    let rest = &commands[bindings.len()..];
    let modified = assigned_names(rest);
    let mut kept = Vec::new();
    for binding in bindings {
        if modified.contains(&binding.0) {
            break;
        }
        kept.push(binding);
    }
    kept
}

fn parse_positional_binding(command: &Command) -> Option<(String, usize)> {
    let Command::Simple(simple) = command else {
        return None;
    };
    let assignment = match simple.words.as_slice() {
        [word] => word,
        [local, word] if local == "local" => word,
        _ => return None,
    };

    let (raw_name, value) = assignment.split_once('=')?;
    if !is_identifier(raw_name) {
        return None;
    }

    let index = parse_positional_index(value)?;
    Some((raw_name.to_string(), index))
}

fn parse_positional_index(value: &str) -> Option<usize> {
    let raw = if is_double_quoted(value) {
        &value[1..value.len() - 1]
    } else {
        value
    };

    if let Some(inner) = raw
        .strip_prefix("${")
        .and_then(|text| text.strip_suffix('}'))
    {
        return inner.parse::<usize>().ok();
    }

    raw.strip_prefix('$')?.parse::<usize>().ok()
}

fn build_function_params(arity: usize, bindings: &[(String, usize)]) -> Vec<String> {
    let mut params = (1..=arity)
        .map(|index| format!("arg{index}"))
        .collect::<Vec<String>>();

    for (raw_name, index) in bindings {
        if *index == 0 || *index > arity {
            continue;
        }
        let target_index = index - 1;
        let candidate = sanitize_param_name(raw_name);
        params[target_index] = unique_param_name(candidate, &params, target_index);
    }

    params
}

fn push_unique_param_name(params: &mut Vec<String>, candidate: String) -> String {
    let base = candidate;
    let mut name = base.clone();
    let mut suffix = 2usize;

    while params.iter().any(|existing| existing == &name) {
        name = format!("{base}_{suffix}");
        suffix += 1;
    }

    params.push(name.clone());
    name
}

fn sanitize_param_name(raw_name: &str) -> String {
    let mut candidate = normalize_identifier(raw_name);
    if is_reserved_keyword(&candidate) {
        candidate.push_str("_param");
    }
    candidate
}

fn unique_param_name(mut candidate: String, params: &[String], current_index: usize) -> String {
    let base = candidate.clone();
    let mut suffix = 2usize;

    while params
        .iter()
        .enumerate()
        .any(|(index, existing)| index != current_index && existing == &candidate)
    {
        candidate = format!("{base}_{suffix}");
        suffix += 1;
    }

    candidate
}

pub(super) fn function_contains_assignment_target(
    commands: &[Command],
    variable_name: &str,
) -> bool {
    let mut found = false;
    for command in commands {
        command.walk(&mut |inner| {
            if let Command::Simple(simple) = inner
                && simple.words.iter().any(|word| {
                    word.split_once('=')
                        .is_some_and(|(name, _)| name == variable_name)
                })
            {
                found = true;
            }
        });
    }
    found
}

fn function_captures_self_call_value(commands: &[Command], raw_function_name: &str) -> bool {
    let mut captured = HashSet::new();
    for command in commands {
        command.walk(&mut |inner| {
            for word in inner.own_words() {
                collect_captured_calls(word, &mut captured);
            }
        });
    }
    captured.contains(raw_function_name)
}
