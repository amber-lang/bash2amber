use crate::bash::ast::*;

use crate::amber::fragments::{
    BlockFragment, FragmentKind, FragmentRenderable, IfChainBranch, IfChainFragment, RawFragment,
};

use super::analysis::assigned_names;
use super::arithmetic::{parse_arithmetic_assignment, render_arithmetic_condition_expr};
use super::context::{RenderContext, VarType};
use super::fallback::statement_from_command;
use super::substitution::render_echo_payload;
use super::syntax::{is_identifier, is_int_literal};
use super::word::{
    parse_assignment, render_condition_expr, render_simple_function_call_expr, word_to_text,
};

pub(super) type RenderCommands = fn(&[Command], &mut RenderContext, bool) -> Vec<FragmentKind>;

#[derive(Debug)]
pub(super) struct CStyleForRangeSpec {
    pub(super) variable: String,
    pub(super) start: String,
    pub(super) end: String,
    pub(super) inclusive: bool,
}

/// Translates `for ((i = a; i < b; i++))` into an Amber range when the loop
/// counts by one and the body does not modify the counter.
pub(super) fn parse_c_style_for_range(
    for_cmd: &CStyleForCommand,
    ctx: &RenderContext,
) -> Option<CStyleForRangeSpec> {
    let init = strip_all_spaces(&for_cmd.init);
    let condition = strip_all_spaces(&for_cmd.condition);
    let update = strip_all_spaces(&for_cmd.update);

    let (variable, start_raw) = init.split_once('=')?;
    if !is_identifier(variable) {
        return None;
    }
    if assigned_names(&for_cmd.body)
        .iter()
        .any(|name| name == variable)
    {
        return None;
    }

    let (cond_var, op, end_raw) = parse_c_style_condition(&condition)?;
    if cond_var != variable {
        return None;
    }

    let update_kind = parse_c_style_update(&update, variable)?;
    let cond_kind = match op {
        "<" | "<=" => CStyleUpdateKind::Increment,
        ">" | ">=" => CStyleUpdateKind::Decrement,
        _ => return None,
    };
    if update_kind != cond_kind {
        return None;
    }

    let start = parse_c_style_bound_expr(start_raw, ctx)?;
    let end = parse_c_style_bound_expr(end_raw, ctx)?;

    // A range does not run when it is empty in the counting direction, but
    // Amber ranges count in whichever direction the bounds point to.
    if let (Ok(start), Ok(end)) = (start.parse::<i64>(), end.parse::<i64>()) {
        let runs = match op {
            "<" => start < end,
            "<=" => start <= end,
            ">" => start > end,
            _ => start >= end,
        };
        if !runs {
            return None;
        }
    } else {
        return None;
    }

    Some(CStyleForRangeSpec {
        variable: variable.to_string(),
        start,
        end,
        inclusive: op.ends_with('='),
    })
}

fn parse_c_style_condition(condition: &str) -> Option<(&str, &str, &str)> {
    for op in ["<=", ">=", "<", ">"] {
        if let Some((lhs, rhs)) = condition.split_once(op)
            && !lhs.is_empty()
            && !rhs.is_empty()
        {
            return Some((lhs, op, rhs));
        }
    }
    None
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum CStyleUpdateKind {
    Increment,
    Decrement,
}

fn parse_c_style_update(update: &str, variable: &str) -> Option<CStyleUpdateKind> {
    if update == format!("{variable}++")
        || update == format!("++{variable}")
        || update == format!("{variable}+=1")
    {
        return Some(CStyleUpdateKind::Increment);
    }
    if update == format!("{variable}--")
        || update == format!("--{variable}")
        || update == format!("{variable}-=1")
    {
        return Some(CStyleUpdateKind::Decrement);
    }
    None
}

fn parse_c_style_bound_expr(raw: &str, ctx: &RenderContext) -> Option<String> {
    if is_int_literal(raw) {
        return Some(raw.to_string());
    }
    let name = raw.strip_prefix('$').unwrap_or(raw);
    if is_identifier(name) {
        let alias = ctx.resolve_var(name)?;
        return (ctx.alias_type(&alias) == VarType::Int).then_some(alias);
    }
    None
}

/// Translates other C-style loops into an Amber `while` loop:
/// `init; while cond { body; update }`.
pub(super) fn render_c_style_while(
    for_cmd: &CStyleForCommand,
    ctx: &mut RenderContext,
    render_commands: RenderCommands,
) -> Option<Vec<FragmentKind>> {
    // `continue` would skip the update.
    if contains_continue(&for_cmd.body) {
        return None;
    }

    let mut fragments = Vec::new();
    let mut scratch = ctx.with_child_scope();
    for part in split_arithmetic_list(&for_cmd.init) {
        fragments.push(render_arithmetic_assignment(part, &mut scratch)?);
    }
    let condition = if for_cmd.condition.trim().is_empty() {
        "true".to_string()
    } else {
        render_arithmetic_condition_expr(&for_cmd.condition, &scratch)?
    };
    let mut loop_ctx = scratch.with_child_scope();
    let mut body = render_commands(&for_cmd.body, &mut loop_ctx, false);
    for part in split_arithmetic_list(&for_cmd.update) {
        body.push(render_arithmetic_assignment(part, &mut loop_ctx)?);
    }
    scratch.merge_from_child(loop_ctx);
    *ctx = scratch;

    fragments.push(
        crate::amber::fragments::WhileFragment {
            condition,
            body: BlockFragment::new(body, true),
        }
        .to_frag(),
    );
    Some(fragments)
}

fn split_arithmetic_list(text: &str) -> Vec<&str> {
    text.split(',')
        .map(str::trim)
        .filter(|part| !part.is_empty())
        .collect()
}

fn contains_continue(commands: &[Command]) -> bool {
    let mut found = false;
    for command in commands {
        command.walk(&mut |inner| {
            if let Command::Simple(simple) = inner
                && simple.words.first().is_some_and(|word| word == "continue")
            {
                found = true;
            }
        });
    }
    found
}

/// Renders an arithmetic assignment (`x = 1`, `x++`, ...) as an Amber
/// statement.
pub(super) fn render_arithmetic_assignment(
    expression: &str,
    ctx: &mut RenderContext,
) -> Option<FragmentKind> {
    let assignment = parse_arithmetic_assignment(expression, ctx)?;
    let value = super::word::TypedExpr::new(assignment.value, VarType::Int);

    let statement = if let Some(alias) = ctx.resolve_var(&assignment.raw_name) {
        let ty = ctx.alias_type(&alias);
        format!("{alias} = {}", value.coerce(ty)?)
    } else {
        let ty = ctx.inferred_type(&assignment.raw_name)?;
        let coerced = value.coerce(ty)?;
        let alias = ctx.declare_var_typed(&assignment.raw_name, ty);
        format!("let {alias} = {coerced}")
    };
    Some(RawFragment { value: statement }.to_frag())
}

fn strip_all_spaces(input: &str) -> String {
    input.chars().filter(|ch| !ch.is_whitespace()).collect()
}

/// `if cond; then x=a; else x=b; fi` → `x = cond then a else b`.
pub(super) fn render_if_ternary_assignment(
    if_cmd: &IfCommand,
    ctx: &mut RenderContext,
) -> Option<String> {
    let else_body = if_cmd.else_body.as_ref()?;
    let ([Command::Simple(then_simple)], [Command::Simple(else_simple)]) =
        (if_cmd.then_body.as_slice(), else_body.as_slice())
    else {
        return None;
    };
    // `local` inside the branches would be scoped differently.
    if then_simple.words.len() != 1 || else_simple.words.len() != 1 {
        return None;
    }

    let condition = render_condition_expr(&if_cmd.condition, ctx)?;

    let mut then_ctx = ctx.with_child_scope();
    let then_assignment = parse_assignment(then_simple, &mut then_ctx)?;

    let mut else_ctx = ctx.with_child_scope();
    let else_assignment = parse_assignment(else_simple, &mut else_ctx)?;

    if then_assignment.raw_name != else_assignment.raw_name
        || then_assignment.is_reassignment != else_assignment.is_reassignment
        || then_assignment.name != else_assignment.name
    {
        return None;
    }

    let lhs = if then_assignment.is_reassignment {
        then_assignment.name.clone()
    } else {
        let declared = ctx.declare_var(&then_assignment.raw_name);
        if declared != then_assignment.name {
            return None;
        }
        format!("let {}", then_assignment.name)
    };

    Some(format!(
        "{lhs} = {condition} then {} else {}",
        then_assignment.value, else_assignment.value
    ))
}

/// Tail statement of a function with a typed return variable
/// (`## (...): Type(name)`): `name=value` becomes `return value`.
pub(super) fn render_tail_return_expr(
    simple: &SimpleCommand,
    ctx: &mut RenderContext,
) -> Option<String> {
    let return_var = ctx.current_return_var()?.to_string();
    let assigns_return_var = simple
        .words
        .first()
        .and_then(|word| word.split_once('='))
        .is_some_and(|(raw_name, _)| raw_name == return_var);
    if assigns_return_var {
        let mut scratch = ctx.with_child_scope();
        return parse_assignment(simple, &mut scratch).map(|assignment| assignment.value);
    }

    render_simple_function_call_expr(simple, ctx)
}

fn case_fallback(case_cmd: &CaseCommand, ctx: &RenderContext) -> FragmentKind {
    RawFragment {
        value: statement_from_command(&Command::Case(case_cmd.clone()), ctx),
    }
    .to_frag()
}

pub(super) fn render_case(
    case_cmd: &CaseCommand,
    ctx: &mut RenderContext,
    return_tail: bool,
    render_commands: RenderCommands,
) -> FragmentKind {
    let Some(subject) = word_to_text(&case_cmd.word, ctx) else {
        return case_fallback(case_cmd, ctx);
    };

    let mut rendered_clauses = Vec::new();
    let mut rendered_else = None::<&CaseClause>;

    for (index, clause) in case_cmd.clauses.iter().enumerate() {
        if !matches!(
            clause.terminator,
            CaseClauseTerminator::Break | CaseClauseTerminator::End
        ) {
            return case_fallback(case_cmd, ctx);
        }

        if clause.patterns.iter().any(|pattern| pattern == "*") {
            // Anything after a catch-all clause is unreachable.
            if index + 1 != case_cmd.clauses.len() {
                return case_fallback(case_cmd, ctx);
            }
            rendered_else = Some(clause);
            continue;
        }

        let mut conditions = Vec::new();
        for pattern in &clause.patterns {
            let Some(condition) = render_case_pattern_condition(&subject, pattern, ctx) else {
                return case_fallback(case_cmd, ctx);
            };
            conditions.push(condition);
        }

        rendered_clauses.push((conditions.join(" or "), clause));
    }

    if rendered_clauses.is_empty() {
        // Only a catch-all clause: its body always runs.
        let Some(clause) = rendered_else else {
            return case_fallback(case_cmd, ctx);
        };
        return FragmentKind::block(render_commands(&clause.body, ctx, return_tail));
    }

    let mut branches = Vec::new();
    for (condition, clause) in rendered_clauses {
        let mut clause_ctx = ctx.with_child_scope();
        let body = BlockFragment::new(
            render_commands(&clause.body, &mut clause_ctx, return_tail),
            true,
        );
        ctx.merge_from_child(clause_ctx);
        branches.push(IfChainBranch { condition, body });
    }

    let else_body = rendered_else.map(|clause| {
        let mut clause_ctx = ctx.with_child_scope();
        let body = BlockFragment::new(
            render_commands(&clause.body, &mut clause_ctx, return_tail),
            true,
        );
        ctx.merge_from_child(clause_ctx);
        body
    });

    IfChainFragment {
        branches,
        else_body,
    }
    .to_frag()
}

fn render_case_pattern_condition(
    subject: &str,
    pattern: &str,
    ctx: &RenderContext,
) -> Option<String> {
    // Unquoted glob characters make the pattern a glob.
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;
    let mut is_glob = false;
    for ch in pattern.chars() {
        if escaped {
            escaped = false;
            continue;
        }
        match ch {
            '\\' if !in_single => escaped = true,
            '\'' if !in_double => in_single = !in_single,
            '"' if !in_single => in_double = !in_double,
            '*' | '?' | '[' | ']' if !in_single && !in_double => is_glob = true,
            // An unquoted expansion is matched as a pattern too.
            '(' | ')' | '|' | '$' | '`' if !in_single && !in_double => return None,
            _ => {}
        }
    }

    if is_glob {
        return render_glob_condition(subject, pattern, ctx);
    }
    let rhs = word_to_text(pattern, ctx)?;
    Some(format!("{subject} == {rhs}"))
}

const GLOB_MATCH_HELPER: &str = "bash_glob_match";

/// Condition matching `subject` against a literal glob pattern (`*.txt`,
/// `[0-9]*`).
pub(super) fn render_glob_condition(
    subject: &str,
    pattern: &str,
    ctx: &RenderContext,
) -> Option<String> {
    if pattern.contains(['\'', '"', '\\', '$', '`', '(', ')', '|']) {
        return None;
    }
    let is_plain = |text: &str| !text.is_empty() && !text.contains(['*', '?', '[', ']']);
    let literal = |text: &str| format!("\"{}\"", text.replace('{', "\\{"));

    if let Some(inner) = pattern
        .strip_prefix('*')
        .and_then(|rest| rest.strip_suffix('*'))
        && is_plain(inner)
    {
        ctx.import("std/text", "text_contains");
        return Some(format!("text_contains({subject}, {})", literal(inner)));
    }
    if let Some(suffix) = pattern.strip_prefix('*')
        && is_plain(suffix)
    {
        ctx.import("std/text", "ends_with");
        return Some(format!("ends_with({subject}, {})", literal(suffix)));
    }
    if let Some(prefix) = pattern.strip_suffix('*')
        && is_plain(prefix)
    {
        ctx.import("std/text", "starts_with");
        return Some(format!("starts_with({subject}, {})", literal(prefix)));
    }

    ctx.use_helper(
        GLOB_MATCH_HELPER,
        &format!(
            "fun {GLOB_MATCH_HELPER}(text: Text, pattern: Text): Bool {{\n    trust $ [[ \"{{text}}\" == {{pattern}} ]] $\n    return status() == 0\n}}"
        ),
    );
    Some(format!(
        "{GLOB_MATCH_HELPER}({subject}, {})",
        literal(pattern)
    ))
}

/// `cond && echo a || echo b` → `echo(cond then a else b)`.
pub(super) fn render_echo_ternary_connection(
    connection: &Connection,
    ctx: &RenderContext,
) -> Option<String> {
    if ctx.echo_return().is_some() {
        return None;
    }
    let Command::Connection(and_connection) = connection.left.as_ref() else {
        return None;
    };
    if connection.op != Connector::Or || and_connection.op != Connector::And {
        return None;
    }

    let condition = render_condition_expr(&and_connection.left, ctx)?;
    let when_true = render_echo_payload(and_connection.right.as_ref(), ctx)?;
    let when_false = render_echo_payload(connection.right.as_ref(), ctx)?;
    let ty = if when_true.ty == when_false.ty {
        when_true.ty
    } else {
        VarType::Text
    };
    Some(format!(
        "echo({condition} then {} else {})",
        when_true.coerce(ty)?,
        when_false.coerce(ty)?
    ))
}
