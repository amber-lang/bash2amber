use crate::bash::ast::*;

use crate::amber::builtins;
use crate::amber::fragments::{
    BlockFragment, FragmentKind, FragmentRenderable, RawFragment, VarStmtFragment,
};

use super::analysis::referenced_names;
use super::bash_word::{has_unquoted_redirection, word_literal_value};
use super::context::{FunctionRenderMode, RenderContext, TypeCommentReturnContract, VarType};
use super::control_flow::render_arithmetic_assignment;
use super::fallback::{command_literal_from_command, statement_from_command};
use super::substitution::render_echo_payload;
use super::syntax::is_identifier;
use super::word::{parse_assignment, render_simple_function_call_expr, word_to_typed};

/// Renders `parts` natively one after another, or the whole command as shell
/// code when one of them has no native form.
fn render_each(
    simple: &SimpleCommand,
    parts: &[SimpleCommand],
    ctx: &mut RenderContext,
) -> Option<FragmentKind> {
    let mut trial = ctx.clone();
    let mut fragments = Vec::new();
    for part in parts {
        match render_simple(part, &mut trial) {
            Some(fragment) if !matches!(&fragment, FragmentKind::Raw(raw) if raw.value.starts_with("trust $")) => {
                fragments.push(fragment)
            }
            _ => return Some(fallback_assignment(simple, ctx)),
        }
    }
    *ctx = trial;
    Some(FragmentKind::block(fragments))
}

/// Splits `local`/`declare` with several names or with the `-a`/`-r` flags
/// into single `local name[=value]` (or plain assignment) commands.
fn split_declaration(simple: &SimpleCommand, ctx: &RenderContext) -> Option<Vec<SimpleCommand>> {
    let first = simple.words.first()?;
    if !matches!(first.as_str(), "local" | "declare" | "typeset") {
        return None;
    }
    let (flags, names): (Vec<&String>, Vec<&String>) = simple.words[1..]
        .iter()
        .partition(|word| word.starts_with('-'));
    let simple_local = first == "local" && flags.is_empty() && names.len() == 1;
    if simple_local || names.is_empty() {
        return None;
    }
    // `-r` (read-only) has no Amber equivalent that Bash code would respect.
    if !flags
        .iter()
        .all(|flag| flag.len() > 1 && flag[1..].chars().all(|c| c == 'a'))
    {
        return None;
    }
    // `declare` in a function declares a local variable.
    let local = first == "local" || ctx.current_function().is_some();
    // `local a=1 b=$a` expands every value before assigning: `b` sees the
    // previous `a`. Values reading a name declared earlier in the statement
    // are therefore assigned first.
    let declared: Vec<&str> = names
        .iter()
        .map(|word| word.split_once('=').map(|(name, _)| name).unwrap_or(word))
        .collect();
    let reads_declared = |word: &str| {
        let value = word.split_once('=').map(|(_, value)| value).unwrap_or("");
        referenced_names(&[Command::Simple(SimpleCommand {
            words: vec![value.to_string()],
        })])
        .iter()
        .any(|name| declared.contains(&name.as_str()))
    };
    let (readers, others): (Vec<&String>, Vec<&String>) =
        names.into_iter().partition(|word| reads_declared(word));
    // A reader of another reader cannot be ordered.
    if readers.len() > 1 {
        return None;
    }
    let names: Vec<&String> = readers.into_iter().chain(others).collect();
    let mut parts = Vec::new();
    for word in names {
        let name = word.split_once('=').map(|(name, _)| name).unwrap_or(word);
        if !is_identifier(name) {
            return None;
        }
        if local {
            parts.push(SimpleCommand {
                words: vec!["local".to_string(), word.clone()],
            });
        } else if word.contains('=') {
            parts.push(SimpleCommand {
                words: vec![word.clone()],
            });
        } else if ctx.resolve_var(name).is_none() {
            // A global `declare x` creates an empty variable; an existing one
            // keeps its value.
            let empty = if flags.is_empty() { "=" } else { "=()" };
            parts.push(SimpleCommand {
                words: vec![format!("{name}{empty}")],
            });
        }
    }
    Some(parts)
}

/// Shell code assigning variables that Amber declares later: declare them
/// first, so that the shell code assigns the Amber variables.
fn fallback_assignment(simple: &SimpleCommand, ctx: &mut RenderContext) -> FragmentKind {
    let mut fragments = Vec::new();
    let is_assignment = |word: &String| {
        word.split_once('=')
            .is_some_and(|(name, _)| is_identifier(name.trim_end_matches('+')))
    };
    // `local x=...` in an Amber function: the Amber variable is local too.
    let words = match simple.words.split_first() {
        Some((first, rest)) if first == "local" && ctx.current_function().is_some() => rest,
        _ => simple.words.as_slice(),
    };
    if words.iter().all(is_assignment) {
        for word in words {
            let Some((name, _)) = word.split_once('=') else {
                continue;
            };
            let name = name.trim_end_matches('+');
            if ctx.resolve_var(name).is_none()
                && let Some(ty) = ctx.inferred_type(name)
            {
                let alias = ctx.declare_var_typed(name, ty);
                fragments.push(
                    VarStmtFragment {
                        name: alias,
                        value: ty.default_value().to_string(),
                        is_reassignment: false,
                    }
                    .to_frag(),
                );
            }
        }
    }
    fragments.push(raw(statement_from_command(
        &Command::Simple(simple.clone()),
        ctx,
    )));
    FragmentKind::block(fragments)
}

pub(super) fn render_simple(
    simple: &SimpleCommand,
    ctx: &mut RenderContext,
) -> Option<FragmentKind> {
    // `local -a x y=1` declares each name in turn.
    if let Some(split) = split_declaration(simple, ctx) {
        return render_each(simple, &split, ctx);
    }

    // `a=1 b=2` assigns from left to right.
    if simple.words.len() > 1
        && simple.words.iter().all(|word| {
            word.split_once('=')
                .is_some_and(|(name, _)| is_identifier(name))
        })
    {
        let split: Vec<SimpleCommand> = simple
            .words
            .iter()
            .map(|word| SimpleCommand {
                words: vec![word.clone()],
            })
            .collect();
        return render_each(simple, &split, ctx);
    }

    if let Some(assignment) = parse_assignment(simple, ctx) {
        // Skip redundant self-assignments like `let first = first` that arise when
        // a fundoc parameter name matches the positional binding variable.
        if !assignment.is_reassignment && assignment.name == assignment.value {
            return None;
        }
        // `x=$(cmd)` fails when `cmd` fails (relevant with `set -e`), while
        // `local x=$(cmd)` takes the status of `local`.
        let is_declaration = simple
            .words
            .first()
            .is_some_and(|word| matches!(word.as_str(), "local" | "declare" | "typeset"));
        let value = match assignment.value.strip_prefix("trust ") {
            Some(failable) if ctx.errexit() && !is_declaration => ctx.handle_failure(failable),
            _ => assignment.value,
        };
        // `arr+=(x)` appends after the highest index, keeping sparse arrays.
        if assignment.is_reassignment
            && ctx.alias_type(&assignment.name).is_array()
            && let Some(items) = value.strip_prefix(&format!("{} + ", assignment.name))
        {
            return Some(raw(format!("{} += {items}", assignment.name)));
        }
        return Some(
            VarStmtFragment {
                name: assignment.name,
                value,
                is_reassignment: assignment.is_reassignment,
            }
            .to_frag(),
        );
    }

    if !simple
        .words
        .iter()
        .any(|word| has_unquoted_redirection(word))
    {
        if simple.words.first().is_some_and(|word| word == "return")
            && let Some(statement) = render_return(&simple.words[1..], ctx)
        {
            return Some(raw(statement));
        }

        if simple.words.first().is_some_and(|word| word == "set")
            && let Some(fragment) = render_set(&simple.words[1..], ctx)
        {
            return Some(fragment);
        }

        if simple.words.first().is_some_and(|word| word == "let")
            && !ctx.errexit()
            && let Some(fragment) = render_let(&simple.words[1..], ctx)
        {
            return Some(fragment);
        }

        if let Some(call) = render_function_call_statement(simple, ctx) {
            return Some(raw(call));
        }

        if simple.words.first().is_some_and(|word| word == "echo")
            && let Some(payload) = render_echo_payload(&Command::Simple(simple.clone()), ctx)
        {
            if let Some(return_type) = ctx.echo_return() {
                // The enclosing function returns its output (see `EchoReturnShapes`).
                if let Some(value) = payload.coerce(return_type) {
                    return Some(raw(format!("return {value}")));
                }
            } else {
                return Some(raw(format!("echo({})", payload.code)));
            }
        }

        // An `echo` that has no native form still returns its output.
        if simple.words.first().is_some_and(|word| word == "echo")
            && let Some(return_type) = ctx.echo_return()
        {
            let output = command_literal_from_command(&Command::Simple(simple.clone()), ctx);
            let output = match return_type {
                VarType::Int => format!("{output} as Int"),
                _ => output,
            };
            return Some(raw(format!("return {output}")));
        }

        if let Some(builtin) = builtins::render_builtin(simple, ctx) {
            let statement = match builtin.strip_prefix("trust ") {
                Some(failable) => ctx.handle_failure(failable),
                None => builtin,
            };
            return Some(raw(statement));
        }
    }

    Some(fallback_assignment(simple, ctx))
}

/// `let "a = 1" b++` evaluates each argument as an arithmetic statement.
fn render_let(args: &[String], ctx: &mut RenderContext) -> Option<FragmentKind> {
    if args.is_empty() {
        return None;
    }
    let mut scratch = ctx.with_child_scope();
    let mut statements = Vec::new();
    for arg in args {
        let expression = word_literal_value(arg, &scratch)?;
        statements.push(render_arithmetic_assignment(&expression, &mut scratch)?);
    }
    *ctx = scratch;
    Some(BlockFragment::new(statements, false).to_frag())
}

/// `return` in a function: failable functions `fail` with non-zero codes.
fn render_return(args: &[String], ctx: &RenderContext) -> Option<String> {
    let failable = ctx.function_failable()?;
    if ctx.echo_return().is_some() || ctx.current_return_var().is_some() {
        return None;
    }
    match args {
        [] => Some("return null".to_string()),
        [code] if code == "0" => Some("return null".to_string()),
        // `return -2` returns 254: Bash keeps the low 8 bits.
        [code] if failable && code.starts_with('-') && code[1..].parse::<i64>().is_ok() => {
            let value = code.parse::<i64>().ok()?.rem_euclid(256);
            Some(if value == 0 {
                "return null".to_string()
            } else {
                format!("fail {value}")
            })
        }
        [code] if failable => {
            let typed = word_to_typed(code, ctx)?;
            let code = match typed.ty {
                VarType::Int => typed.code,
                VarType::Text => format!("{} as Int", typed.code),
                _ => return None,
            };
            Some(format!("fail {code}"))
        }
        _ => None,
    }
}

/// `set -e` is emulated (Amber runs commands in `&&`/`||` lists, where Bash
/// ignores `errexit`); other options are passed to the shell.
fn render_set(args: &[String], ctx: &RenderContext) -> Option<FragmentKind> {
    let mut kept = Vec::new();
    let mut changed = false;
    let mut iter = args.iter().peekable();
    while let Some(arg) = iter.next() {
        // Everything after `--` (or the first non-option) is a positional
        // parameter.
        if arg == "--" || !(arg.starts_with('-') || arg.starts_with('+')) {
            kept.push(arg.clone());
            kept.extend(iter.by_ref().cloned());
            break;
        }
        if (arg == "-o" || arg == "+o") && iter.peek().is_some_and(|next| *next == "errexit") {
            iter.next();
            ctx.set_errexit(arg == "-o");
            changed = true;
            continue;
        }
        let is_flags = (arg.starts_with('-') || arg.starts_with('+'))
            && arg.len() > 1
            && arg[1..].chars().all(|c| c.is_ascii_alphabetic());
        if is_flags && arg.contains('e') {
            ctx.set_errexit(arg.starts_with('-'));
            changed = true;
            let rest: String = arg[1..].chars().filter(|c| *c != 'e').collect();
            if !rest.is_empty() {
                kept.push(format!("{}{rest}", &arg[..1]));
            }
            continue;
        }
        kept.push(arg.clone());
    }
    if !changed {
        return None;
    }
    if kept.is_empty() {
        return Some(BlockFragment::new(Vec::new(), false).to_frag());
    }
    let mut words = vec!["set".to_string()];
    words.extend(kept);
    Some(raw(command_literal_from_command(
        &Command::Simple(SimpleCommand { words }),
        ctx,
    )))
}

fn raw(value: String) -> FragmentKind {
    RawFragment { value }.to_frag()
}

fn render_function_call_statement(
    simple: &SimpleCommand,
    ctx: &mut RenderContext,
) -> Option<String> {
    let function_name = simple.words.first()?;
    let sig = ctx.resolve_function(function_name)?.clone();
    if sig.render_mode == FunctionRenderMode::FullFallback {
        return None;
    }

    let expr = render_simple_function_call_expr(simple, ctx)?;

    if let Some(return_type) = sig.echo_return {
        // The function returns what it would print.
        if let Some(enclosing) = ctx.echo_return() {
            let typed = super::word::TypedExpr::new(expr, return_type);
            return Some(format!("return {}", typed.coerce(enclosing)?));
        }
        return Some(format!("echo({expr})"));
    }

    if sig.returns_value
        && let Some(type_signature) = sig.typed_signature
        && let TypeCommentReturnContract::TypedVariable { variable_name, .. } =
            type_signature.return_contract
    {
        let existing = ctx.resolve_var(&variable_name);
        let target = existing
            .clone()
            .unwrap_or_else(|| ctx.declare_var(&variable_name));
        if existing.is_some() {
            return Some(format!("{target} = {expr}"));
        }
        return Some(format!("let {target} = {expr}"));
    }

    if sig.failable {
        return Some(ctx.handle_failure(&expr));
    }

    Some(expr)
}
