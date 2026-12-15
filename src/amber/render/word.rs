use crate::bash::ast::*;

use super::arithmetic::{parse_arithmetic_expansion, render_arithmetic_condition_expr};
use super::bash_word::{
    WordPart, has_unquoted_redirection, has_unquoted_text_expansion, parse_word_parts,
    parts_to_text_content,
};
use super::context::{FunctionRenderMode, RenderContext, VarType};
use super::substitution::{
    parse_and_or_command_substitution_expression,
    parse_function_call_command_substitution_expression,
    parse_generic_command_substitution_expression, parse_if_command_substitution_expression,
};
use super::syntax::{is_identifier, is_int_literal};

/// An Amber expression together with its type.
#[derive(Debug, Clone)]
pub(super) struct TypedExpr {
    pub(super) code: String,
    pub(super) ty: VarType,
    /// True when Bash would apply word splitting / globbing to the value
    /// (an unquoted expansion of a text variable).
    pub(super) split_sensitive: bool,
}

impl TypedExpr {
    pub(super) fn new(code: impl Into<String>, ty: VarType) -> Self {
        Self {
            code: code.into(),
            ty,
            split_sensitive: false,
        }
    }

    /// Converts the expression to the requested type when that is lossless.
    pub(super) fn coerce(&self, target: VarType) -> Option<String> {
        if self.ty == target {
            return Some(self.code.clone());
        }
        match (self.ty, target) {
            (VarType::Int, VarType::Text) => {
                if is_int_literal(&self.code) {
                    Some(format!("\"{}\"", self.code))
                } else {
                    Some(format!("\"{{{}}}\"", self.code))
                }
            }
            (VarType::Text, VarType::Int) => {
                let inner = self.code.strip_prefix('"')?.strip_suffix('"')?;
                is_int_literal(inner).then(|| inner.to_string())
            }
            _ => None,
        }
    }
}

pub(super) struct AssignmentRender {
    pub(super) raw_name: String,
    pub(super) name: String,
    pub(super) value: String,
    pub(super) is_reassignment: bool,
}

pub(super) fn parse_assignment(
    simple: &SimpleCommand,
    ctx: &mut RenderContext,
) -> Option<AssignmentRender> {
    let first_word = simple.words.first()?;
    if simple
        .words
        .iter()
        .any(|word| has_unquoted_redirection(word))
    {
        return None;
    }

    let (is_local, assignment_index) = if first_word == "local" {
        if simple.words.len() != 2 {
            return None;
        }
        (true, 1usize)
    } else {
        (false, 0usize)
    };

    let assignment_word = simple.words.get(assignment_index)?;

    // `local name` declares an empty variable.
    if is_local && is_identifier(assignment_word) {
        let ty = ctx.inferred_type(assignment_word)?;
        let name = ctx.declare_local_var(assignment_word);
        return Some(AssignmentRender {
            raw_name: assignment_word.clone(),
            name,
            value: ty.default_value().to_string(),
            is_reassignment: false,
        });
    }

    let (raw_name, first_value) = assignment_word.split_once('=')?;
    if !is_local
        && simple.words.len() == 1
        && let Some(assignment) = parse_element_assignment(raw_name, first_value, ctx)
    {
        return Some(assignment);
    }
    if let Some(raw_name) = raw_name.strip_suffix('+') {
        if is_local || simple.words.len() != 1 {
            return None;
        }
        return parse_append_assignment(raw_name, first_value, ctx);
    }
    if !is_identifier(raw_name) {
        return None;
    }

    let existing_type = if is_local {
        None
    } else {
        ctx.var_type(raw_name)
    };
    let is_reassignment = existing_type.is_some();
    let target_type = match existing_type {
        Some(ty) => ty,
        None => ctx.inferred_type(raw_name)?,
    };

    let mut full_value = first_value.to_string();
    for word in simple.words.iter().skip(assignment_index + 1) {
        full_value.push(' ');
        full_value.push_str(word);
    }
    let has_extra_words = simple.words.len() > assignment_index + 1;

    let value = if full_value.trim_start().starts_with('(') {
        if !target_type.is_array() {
            return None;
        }
        render_bash_array(&full_value, target_type.element(), ctx)?
    } else {
        if target_type.is_array() {
            return None;
        }
        let typed = if has_extra_words {
            // `x=$(cmd arg)` is split into several words by the parser, while
            // `x=1 cmd` runs a command with a temporary environment.
            if !full_value.starts_with("$(") {
                return None;
            }
            render_substitution_value(&full_value, ctx)?
        } else {
            render_assignment_value(first_value, ctx)?
        };
        typed.coerce(target_type)?
    };

    let name = if is_local {
        ctx.declare_local_var(raw_name)
    } else if is_reassignment {
        ctx.resolve_var(raw_name)?
    } else {
        ctx.declare_var_typed(raw_name, target_type)
    };

    Some(AssignmentRender {
        raw_name: raw_name.to_string(),
        name,
        value,
        is_reassignment,
    })
}

/// `arr[index]=value` on an array known to Amber.
fn parse_element_assignment(
    target: &str,
    value: &str,
    ctx: &RenderContext,
) -> Option<AssignmentRender> {
    let (raw_name, index) = target.strip_suffix(']')?.split_once('[')?;
    if !is_identifier(raw_name) || index.trim_start().starts_with('-') {
        return None;
    }
    let alias = ctx.resolve_var(raw_name)?;
    let ty = ctx.alias_type(&alias);
    if !ty.is_array() {
        return None;
    }
    let index = super::arithmetic::render_arithmetic_int(index, ctx)?;
    let value = render_assignment_value(value, ctx)?.coerce(ty.element())?;
    Some(AssignmentRender {
        raw_name: raw_name.to_string(),
        name: format!("{alias}[{index}]"),
        value,
        is_reassignment: true,
    })
}

/// `name+=value` on a variable already known to Amber.
fn parse_append_assignment(
    raw_name: &str,
    value: &str,
    ctx: &mut RenderContext,
) -> Option<AssignmentRender> {
    if !is_identifier(raw_name) {
        return None;
    }
    let alias = ctx.resolve_var(raw_name)?;
    let ty = ctx.alias_type(&alias);
    let rendered = if ty.is_array() {
        let items = render_bash_array(value, ty.element(), ctx)?;
        format!("{alias} + {items}")
    } else if ty == VarType::Text {
        let addition = render_assignment_value(value, ctx)?.coerce(VarType::Text)?;
        format!("{alias} + {addition}")
    } else {
        // `+=` concatenates text even for numeric variables.
        return None;
    };
    Some(AssignmentRender {
        raw_name: raw_name.to_string(),
        name: alias,
        value: rendered,
        is_reassignment: true,
    })
}

fn render_substitution_value(value: &str, ctx: &RenderContext) -> Option<TypedExpr> {
    if let Some(expr) = parse_arithmetic_expansion(value, ctx) {
        return Some(TypedExpr::new(expr, VarType::Int));
    }
    if let Some(expr) = parse_if_command_substitution_expression(value, ctx) {
        return Some(expr);
    }
    if let Some(expr) = parse_and_or_command_substitution_expression(value, ctx) {
        return Some(expr);
    }
    if let Some(expr) = parse_function_call_command_substitution_expression(value, ctx) {
        return Some(expr);
    }
    if is_whole_command_substitution(value) {
        return parse_generic_command_substitution_expression(value, ctx)
            .map(|code| TypedExpr::new(code, VarType::Text));
    }
    None
}

/// Renders the right-hand side of a scalar assignment. Assignments are not
/// subject to word splitting, so unquoted variables are fine here.
fn render_assignment_value(value: &str, ctx: &RenderContext) -> Option<TypedExpr> {
    if value.is_empty() {
        return Some(TypedExpr::new("\"\"", VarType::Text));
    }
    if value.starts_with("$(") {
        return render_substitution_value(value, ctx);
    }
    let mut typed = word_to_typed(value, ctx)?;
    typed.split_sensitive = false;
    Some(typed)
}

/// True when the value is exactly one `$(...)` command substitution.
fn is_whole_command_substitution(value: &str) -> bool {
    let trimmed = value.trim();
    let Some(inner) = trimmed.strip_prefix("$(") else {
        return false;
    };
    if inner.starts_with('(') {
        return false;
    }
    let mut depth = 1usize;
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;
    for (index, ch) in inner.char_indices() {
        if escaped {
            escaped = false;
            continue;
        }
        match ch {
            '\\' if !in_single => escaped = true,
            '\'' if !in_double => in_single = !in_single,
            '"' if !in_single => in_double = !in_double,
            '(' if !in_single && !in_double => depth += 1,
            ')' if !in_single && !in_double => {
                depth -= 1;
                if depth == 0 {
                    return index == inner.len() - 1;
                }
            }
            _ => {}
        }
    }
    false
}

/// Renders a Bash word as a typed Amber expression.
pub(super) fn word_to_typed(word: &str, ctx: &RenderContext) -> Option<TypedExpr> {
    if is_int_literal(word) {
        return Some(TypedExpr::new(word, VarType::Int));
    }

    if let Some(expr) = parse_arithmetic_expansion(word, ctx) {
        return Some(TypedExpr::new(expr, VarType::Int));
    }

    let parts = parse_word_parts(word, ctx)?;
    if let [WordPart::Var { alias, ty, quoted }] = parts.as_slice() {
        return Some(TypedExpr {
            code: alias.clone(),
            ty: *ty,
            split_sensitive: !quoted && *ty == VarType::Text,
        });
    }
    if let [WordPart::Expr(code)] = parts.as_slice() {
        return Some(TypedExpr::new(code.clone(), VarType::Int));
    }

    Some(TypedExpr {
        code: format!("\"{}\"", parts_to_text_content(&parts)),
        ty: VarType::Text,
        split_sensitive: has_unquoted_text_expansion(&parts),
    })
}

/// Renders a Bash word as an Amber `Text` expression.
pub(crate) fn word_to_text(word: &str, ctx: &RenderContext) -> Option<String> {
    word_to_typed(word, ctx)?.coerce(VarType::Text)
}

/// Renders a Bash word used as a command argument. Unquoted text variables
/// would be split by Bash, so they are not supported.
pub(crate) fn arg_to_text(word: &str, ctx: &RenderContext) -> Option<String> {
    let typed = word_to_typed(word, ctx)?;
    if typed.split_sensitive {
        return None;
    }
    typed.coerce(VarType::Text)
}

/// Renders a Bash word as an Amber `Int` expression.
pub(crate) fn word_to_int(word: &str, ctx: &RenderContext) -> Option<String> {
    word_to_typed(word, ctx)?.coerce(VarType::Int)
}

/// Joins command arguments into a single text literal (`echo a "$b"` →
/// `"a {b}"`).
pub(super) fn args_to_text_literal(words: &[String], ctx: &RenderContext) -> Option<String> {
    let mut content = String::new();
    for (index, word) in words.iter().enumerate() {
        if index > 0 {
            content.push(' ');
        }
        let parts = parse_word_parts(word, ctx)?;
        if has_unquoted_text_expansion(&parts) {
            return None;
        }
        content.push_str(&parts_to_text_content(&parts));
    }
    Some(format!("\"{content}\""))
}

/// Renders a command used as a condition as an Amber `Bool` expression.
/// Returns `None` when the condition has to be evaluated by the shell.
pub(super) fn render_condition_expr(command: &Command, ctx: &RenderContext) -> Option<String> {
    match command {
        Command::Connection(connection) => {
            let op = match connection.op {
                Connector::And => "and",
                Connector::Or => "or",
                Connector::Pipe => return None,
            };
            let left = render_condition_expr(&connection.left, ctx)?;
            let right = render_condition_expr(&connection.right, ctx)?;
            Some(format!("({left}) {op} ({right})"))
        }
        Command::Arithmetic(arith) => render_arithmetic_condition_expr(&arith.expression, ctx),
        Command::Not(inner) => Some(format!("not ({})", render_condition_expr(inner, ctx)?)),
        Command::Simple(simple) => {
            if simple
                .words
                .iter()
                .any(|word| has_unquoted_redirection(word))
            {
                return None;
            }
            match simple.words.as_slice() {
                [word] if word == "true" || word == ":" => Some("true".to_string()),
                [word] if word == "false" => Some("false".to_string()),
                [bang, rest @ ..] if bang == "!" && !rest.is_empty() => {
                    let inner = Command::Simple(SimpleCommand {
                        words: rest.to_vec(),
                    });
                    let rendered = render_condition_expr(&inner, ctx)?;
                    Some(format!("not ({rendered})"))
                }
                _ => parse_test_expression(&simple.words, ctx),
            }
        }
        _ => None,
    }
}

fn parse_test_expression(words: &[String], ctx: &RenderContext) -> Option<String> {
    let (inner, is_double_bracket) = match words {
        [open, inner @ .., close] if open == "[" && close == "]" => (inner, false),
        [open, inner @ .., close] if open == "[[" && close == "]]" => (inner, true),
        [test, inner @ ..] if test == "test" => (inner, false),
        _ => return None,
    };
    render_test_operands(inner, is_double_bracket, ctx)
}

/// Last position of `op` outside of parentheses (operators are
/// left-associative, so the last one splits the expression).
fn top_level_position(words: &[String], op: &str) -> Option<usize> {
    let mut depth = 0isize;
    let mut found = None;
    for (index, word) in words.iter().enumerate() {
        match word.as_str() {
            "(" => depth += 1,
            ")" => depth -= 1,
            word if word == op && depth == 0 => found = Some(index),
            _ => {}
        }
        if depth < 0 {
            return Some(index);
        }
    }
    found
}

fn render_test_operands(
    inner: &[String],
    is_double_bracket: bool,
    ctx: &RenderContext,
) -> Option<String> {
    // `[[ a || b && (c) ]]`: `||` binds weakest, then `&&`, then `!`.
    if is_double_bracket {
        for (op, amber_op) in [("||", "or"), ("&&", "and")] {
            if let Some(index) = top_level_position(inner, op) {
                let left = render_test_operands(&inner[..index], true, ctx)?;
                let right = render_test_operands(&inner[index + 1..], true, ctx)?;
                return Some(format!("({left}) {amber_op} ({right})"));
            }
        }
        if let [open, rest @ .., close] = inner
            && open == "("
            && close == ")"
            && top_level_position(rest, ")").is_none()
        {
            return render_test_operands(rest, true, ctx);
        }
    }
    match inner {
        [bang, rest @ ..] if bang == "!" && !rest.is_empty() => {
            let rendered = render_test_operands(rest, is_double_bracket, ctx)?;
            Some(format!("not ({rendered})"))
        }
        [lhs, op, rhs] => {
            match op.as_str() {
                "=" | "==" | "!=" => {
                    // In `[[ ]]` an unquoted right-hand side is a glob pattern.
                    if is_double_bracket && !is_pattern_free(rhs) {
                        return None;
                    }
                    let lhs = word_to_text(lhs, ctx)?;
                    let rhs = word_to_text(rhs, ctx)?;
                    let op = if op == "!=" { "!=" } else { "==" };
                    Some(format!("{lhs} {op} {rhs}"))
                }
                "-eq" | "-ne" | "-gt" | "-lt" | "-ge" | "-le" => {
                    let lhs = word_to_int(lhs, ctx)?;
                    let rhs = word_to_int(rhs, ctx)?;
                    let op = match op.as_str() {
                        "-eq" => "==",
                        "-ne" => "!=",
                        "-gt" => ">",
                        "-lt" => "<",
                        "-ge" => ">=",
                        _ => "<=",
                    };
                    Some(format!("{lhs} {op} {rhs}"))
                }
                _ => None,
            }
        }
        [op, operand] if op == "-z" || op == "-n" => {
            let expr = word_to_text(operand, ctx)?;
            let op = if op == "-z" { "==" } else { "!=" };
            Some(format!("{expr} {op} \"\""))
        }
        [operand] if !operand.starts_with('-') || operand.len() == 1 => {
            let expr = word_to_text(operand, ctx)?;
            Some(format!("{expr} != \"\""))
        }
        _ => None,
    }
}

/// True when a `[[ ]]` comparison operand contains no unquoted glob characters.
fn is_pattern_free(word: &str) -> bool {
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;
    for ch in word.chars() {
        if escaped {
            escaped = false;
            continue;
        }
        match ch {
            '\\' if !in_single => escaped = true,
            '\'' if !in_double => in_single = !in_single,
            '"' if !in_single => in_double = !in_double,
            // An unquoted expansion is matched as a pattern too.
            '*' | '?' | '[' | '(' | '$' | '`' if !in_single && !in_double => return false,
            _ => {}
        }
    }
    true
}

/// Renders the item list of `for x in ...` as an Amber array expression and
/// the element type.
pub(super) fn render_for_items(items: &[String], ctx: &RenderContext) -> Option<(String, VarType)> {
    if items.is_empty() {
        return None;
    }

    if let [item] = items
        && let Some(var) = parse_array_iteration(item, ctx)
    {
        let ty = ctx.alias_type(&var);
        return Some((var, ty.element()));
    }

    let typed = items
        .iter()
        .map(|item| {
            let typed = word_to_typed(item, ctx)?;
            (!typed.split_sensitive).then_some(typed)
        })
        .collect::<Option<Vec<TypedExpr>>>()?;

    let element = if typed.iter().all(|item| item.ty == VarType::Int) {
        VarType::Int
    } else {
        VarType::Text
    };
    let entries = typed
        .iter()
        .map(|item| item.coerce(element))
        .collect::<Option<Vec<String>>>()?
        .join(", ");
    Some((format!("[{entries}]"), element))
}

fn parse_array_iteration(word: &str, ctx: &RenderContext) -> Option<String> {
    // Only the quoted form iterates over elements without word splitting.
    let raw = word.strip_prefix('"')?.strip_suffix('"')?;
    let inside = raw.strip_prefix("${")?.strip_suffix('}')?;
    let name = inside.strip_suffix("[@]")?;
    let alias = ctx.resolve_var(name)?;
    ctx.alias_type(&alias).is_array().then_some(alias)
}

fn render_bash_array(value: &str, element: VarType, ctx: &RenderContext) -> Option<String> {
    let trimmed = value.trim();
    let inner = trimmed.strip_prefix('(')?.strip_suffix(')')?;
    let mut rendered = Vec::new();
    for token in tokenize_bash_array_items(inner) {
        let typed = word_to_typed(&token, ctx)?;
        if typed.split_sensitive {
            return None;
        }
        rendered.push(typed.coerce(element)?);
    }
    if rendered.is_empty() {
        return Some(format!("[{}]", element.amber_name()));
    }
    Some(format!("[{}]", rendered.join(", ")))
}

fn tokenize_bash_array_items(inner: &str) -> Vec<String> {
    let mut result = Vec::new();
    let mut current = String::new();
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;

    for ch in inner.chars() {
        if escaped {
            current.push(ch);
            escaped = false;
            continue;
        }

        if ch == '\\' && !in_single {
            current.push(ch);
            escaped = true;
            continue;
        }

        if ch == '\'' && !in_double {
            in_single = !in_single;
            current.push(ch);
            continue;
        }

        if ch == '"' && !in_single {
            in_double = !in_double;
            current.push(ch);
            continue;
        }

        if !in_single && !in_double && ch.is_whitespace() {
            if !current.is_empty() {
                result.push(std::mem::take(&mut current));
            }
            continue;
        }

        current.push(ch);
    }

    if !current.is_empty() {
        result.push(current);
    }

    result
}

pub(super) fn render_simple_function_call_expr(
    simple: &SimpleCommand,
    ctx: &RenderContext,
) -> Option<String> {
    let function_name = simple.words.first()?;
    let sig = ctx.resolve_function(function_name)?;
    if sig.render_mode == FunctionRenderMode::FullFallback {
        return None;
    }
    if simple
        .words
        .iter()
        .any(|word| has_unquoted_redirection(word))
    {
        return None;
    }
    let raw_args = &simple.words[1..];

    // Amber validates the number of arguments.
    if raw_args.len() != sig.arity {
        return None;
    }

    let args = raw_args
        .iter()
        .zip(&sig.param_types)
        .map(|(arg, ty)| word_to_typed(arg, ctx)?.coerce(*ty))
        .collect::<Option<Vec<String>>>()?;

    Some(format!("{}({})", sig.amber_name, args.join(", ")))
}
