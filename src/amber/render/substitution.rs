use crate::amber::builtins;
use crate::bash::ast::*;
use crate::bash::parser;

use super::context::{RenderContext, VarType};
use super::fallback::{command_literal_from_command, command_literal_from_shell};
use super::word::{
    TypedExpr, args_to_text_literal, render_condition_expr, render_simple_function_call_expr,
    word_to_typed,
};

/// Builds `condition then a else b` with both branches of the same type.
fn ternary(condition: String, when_true: TypedExpr, when_false: TypedExpr) -> Option<TypedExpr> {
    let ty = if when_true.ty == when_false.ty {
        when_true.ty
    } else {
        VarType::Text
    };
    Some(TypedExpr::new(
        format!(
            "{condition} then {} else {}",
            when_true.coerce(ty)?,
            when_false.coerce(ty)?
        ),
        ty,
    ))
}

/// `cond && echo a || echo b` as an Amber ternary expression.
pub(super) fn render_and_or_ternary_expr(
    command: &Command,
    ctx: &RenderContext,
) -> Option<TypedExpr> {
    let Command::Connection(or_connection) = command else {
        return None;
    };
    if or_connection.op != Connector::Or {
        return None;
    }
    let Command::Connection(and_connection) = or_connection.left.as_ref() else {
        return None;
    };
    if and_connection.op != Connector::And {
        return None;
    }

    let condition = render_condition_expr(&and_connection.left, ctx)?;
    let when_true = render_echo_payload(and_connection.right.as_ref(), ctx)?;
    let when_false = render_echo_payload(or_connection.right.as_ref(), ctx)?;
    ternary(condition, when_true, when_false)
}

/// The value printed by an `echo` command (`echo` adds no other output).
pub(super) fn render_echo_payload(command: &Command, ctx: &RenderContext) -> Option<TypedExpr> {
    let Command::Simple(simple) = command else {
        return None;
    };
    if let Some(sig) = ctx.resolve_function(simple.words.first()?)
        && let Some(ty) = sig.echo_return
    {
        return Some(TypedExpr::new(
            render_simple_function_call_expr(simple, ctx)?,
            ty,
        ));
    }
    if simple.words.first()? != "echo" {
        return None;
    }
    // `v=-n; echo "$v"` passes an option to echo.
    if let Some(first) = simple.words.get(1)
        && let Some(name) = leading_variable_name(first)
        && ctx.type_info().may_be_echo_option(name)
    {
        return None;
    }
    match &simple.words[1..] {
        [] => Some(TypedExpr::new("\"\"", VarType::Text)),
        [word] => {
            if word.starts_with('-') {
                return None;
            }
            let typed = word_to_typed(word, ctx)?;
            (!typed.split_sensitive).then_some(typed)
        }
        words => {
            if words[0].starts_with('-') {
                return None;
            }
            Some(TypedExpr::new(
                args_to_text_literal(words, ctx)?,
                VarType::Text,
            ))
        }
    }
}

/// Name of the variable a word starts with (`"$v..."`, `${v}...`).
fn leading_variable_name(word: &str) -> Option<&str> {
    let rest = word.trim_start_matches('"').strip_prefix('$')?;
    let rest = rest.strip_prefix('{').unwrap_or(rest);
    let end = rest
        .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
        .unwrap_or(rest.len());
    (end > 0).then(|| &rest[..end])
}

fn substitution_inner(value: &str) -> Option<&str> {
    value.trim().strip_prefix("$(")?.strip_suffix(')')
}

fn parse_single_command(inner: &str) -> Option<Command> {
    let mut parsed = parser::parse(inner.trim(), None).ok()?;
    if parsed.statements.len() != 1 {
        return None;
    }
    parsed.statements.pop()
}

pub(super) fn parse_if_command_substitution_expression(
    value: &str,
    ctx: &RenderContext,
) -> Option<TypedExpr> {
    let Command::If(if_cmd) = parse_single_command(substitution_inner(value)?)? else {
        return None;
    };

    let condition = render_condition_expr(&if_cmd.condition, ctx)?;
    let when_true = single_echo_payload(&if_cmd.then_body, ctx)?;
    let when_false = single_echo_payload(if_cmd.else_body.as_ref()?, ctx)?;
    ternary(condition, when_true, when_false)
}

pub(super) fn parse_and_or_command_substitution_expression(
    value: &str,
    ctx: &RenderContext,
) -> Option<TypedExpr> {
    let command = parse_single_command(substitution_inner(value)?)?;
    render_and_or_ternary_expr(&command, ctx)
}

pub(super) fn parse_function_call_command_substitution_expression(
    value: &str,
    ctx: &RenderContext,
) -> Option<TypedExpr> {
    let Command::Simple(simple) = parse_single_command(substitution_inner(value)?)? else {
        return None;
    };
    let sig = ctx.resolve_function(simple.words.first()?)?;
    // Only functions that return their output can be captured.
    let return_type = sig.echo_return?;
    let call = render_simple_function_call_expr(&simple, ctx)?;
    Some(TypedExpr::new(call, return_type))
}

pub(super) fn parse_generic_command_substitution_expression(
    value: &str,
    ctx: &RenderContext,
) -> Option<String> {
    let inner = substitution_inner(value)?.trim();
    if inner.is_empty() {
        return None;
    }

    if let Some(command) = parse_single_command(inner) {
        if let Command::Simple(simple) = &command
            && let Some(builtin_expr) = builtins::render_builtin_expr(simple, ctx)
        {
            return Some(builtin_expr);
        }
        return Some(command_literal_from_command(&command, ctx));
    }

    Some(command_literal_from_shell(inner, ctx))
}

fn single_echo_payload(body: &[Command], ctx: &RenderContext) -> Option<TypedExpr> {
    match body {
        [command] => render_echo_payload(command, ctx),
        _ => None,
    }
}
