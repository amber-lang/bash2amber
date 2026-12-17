mod analysis;
mod arithmetic;
mod bash_word;
pub(crate) mod context;
mod control_flow;
mod fallback;
mod function;
mod locals;
mod simple_cmd;
mod substitution;
mod syntax;
mod type_comment;
mod types;
pub(crate) mod word;

use std::collections::{BTreeMap, BTreeSet, HashSet};
use std::rc::Rc;

use crate::amber::fragments::{
    BlockFragment, ForFragment, FragmentKind, FragmentRenderable, IfFragment, TranslateMetadata,
    VarStmtFragment, WhileFragment,
};
use crate::bash::ast::*;

use analysis::{assigned_names, loop_carried_names, referenced_names, shell_assigned_names};
use bash_word::has_unquoted_redirection;
use context::{RenderContext, SharedState, VarType};
use control_flow::{
    parse_c_style_for_range, render_arithmetic_assignment, render_c_style_while, render_case,
    render_echo_ternary_connection, render_if_ternary_assignment, render_tail_return_expr,
};
use fallback::{command_literal_from_command, statement_from_command};
use function::{EchoReturnShapes, preregister_function_signatures, render_function};
use simple_cmd::render_simple;
use syntax::is_identifier;
use type_comment::collect_function_hints;
use word::{render_condition_expr, render_for_items, render_simple_function_call_expr};

pub fn render_program(
    program: &Program,
    source: Option<&str>,
    source_path: Option<&str>,
) -> String {
    let program = &locals::normalize_function_locals(program);
    let hints = source.map(collect_function_hints).unwrap_or_default();
    let shapes = EchoReturnShapes::new(program);
    let (dynamic_scope_functions, dynamically_scoped) = function::dynamic_scope_functions(program);
    let mut type_info = types::infer_types(program, &shapes);
    type_info.set_dynamically_scoped(dynamically_scoped);
    let type_info = Rc::new(type_info);
    let mut forced_shell_functions: HashSet<String> = dynamic_scope_functions;
    forced_shell_functions.extend(function::functions_named_in_words(program));
    forced_shell_functions.extend(function::nested_functions(program));

    // Functions called from shell code have to be Bash functions. Which calls
    // end up in shell code is only known after rendering, so render again
    // until no new function has to be moved to Bash.
    loop {
        let shared = Rc::new(SharedState::default());
        let mut ctx = RenderContext::new(
            hints.clone(),
            source_path.map(ToOwned::to_owned),
            Rc::clone(&type_info),
            Rc::new(forced_shell_functions.clone()),
            Rc::clone(&shared),
        );
        let items = render_commands(&program.statements, &mut ctx, false);

        let shell_calls = shared.shell_calls();
        let before = forced_shell_functions.len();
        forced_shell_functions.extend(shell_calls);
        if forced_shell_functions.len() == before {
            shared.show_warnings();
            return finish_program(program, items, shared.imports(), shared.helpers());
        }
    }
}

fn finish_program(
    program: &Program,
    mut items: Vec<FragmentKind>,
    imports: BTreeMap<String, BTreeSet<String>>,
    helpers: Vec<String>,
) -> String {
    // A Bash script exits with the status of its last command.
    let mut last = items.last();
    while let Some(FragmentKind::Block(block)) = last {
        last = block.statements.last();
    }
    if let Some(FragmentKind::Raw(last)) = last
        && last.value.starts_with("trust $ ")
        && !program.statements.last().is_some_and(is_exit_command)
    {
        items.push(FragmentKind::raw("exit(status())".to_string()));
    }

    let mut output = String::new();
    for (module, names) in imports {
        let names = names.into_iter().collect::<Vec<String>>().join(", ");
        output.push_str(&format!("import {{ {names} }} from \"{module}\"\n"));
    }
    if !output.is_empty() {
        output.push('\n');
    }
    for helper in helpers {
        output.push_str(&helper);
        output.push_str("\n\n");
    }

    output.push_str(&FragmentKind::block(items).to_string(&mut TranslateMetadata::default()));
    if !output.is_empty() && !output.ends_with('\n') {
        output.push('\n');
    }
    output
}

fn declare(alias: String, ty: VarType) -> FragmentKind {
    VarStmtFragment {
        name: alias,
        value: ty.default_value().to_string(),
        is_reassignment: false,
    }
    .to_frag()
}

fn render_commands(
    commands: &[Command],
    ctx: &mut RenderContext,
    return_tail: bool,
) -> Vec<FragmentKind> {
    preregister_function_signatures(commands, ctx);

    let mut fragments = Vec::new();
    let mut globals_declared = false;
    let outer_refs = ctx.outer_refs();
    let mut skip_next_return = false;
    let mut skip_merged = false;

    for (index, command) in commands.iter().enumerate() {
        if skip_merged {
            skip_merged = false;
            continue;
        }
        let mut later: HashSet<String> = referenced_names(&commands[index + 1..]);
        later.extend(outer_refs.iter().cloned());

        // Variables set by functions must exist before any function body uses
        // them, so they are all declared before the first function.
        if !globals_declared && matches!(command, Command::Function(_)) {
            globals_declared = true;
            for function in commands.iter().filter_map(|command| match command {
                Command::Function(function) => Some(function),
                _ => None,
            }) {
                let Some(sig) = ctx.resolve_function(&function.name).cloned() else {
                    continue;
                };
                for (name, ty) in sig.global_vars {
                    if ctx.resolve_var(&name).is_none() {
                        let alias = ctx.declare_var_typed(&name, ty);
                        fragments.push(declare(alias, ty));
                    }
                }
            }
        }

        // Bash variables assigned inside a block stay visible after it, while
        // Amber variables are block scoped: declare them up front.
        if is_block_command(command) && !renders_as_ternary_assignment(command, ctx) {
            let loop_refs = loop_condition_refs(command);
            let carried = loop_carried_names(command);
            for name in assigned_names(std::slice::from_ref(command)) {
                if ctx.resolve_var(&name).is_some()
                    || !(later.contains(&name)
                        || loop_refs.contains(&name)
                        || carried.contains(&name))
                {
                    continue;
                }
                if let Some(ty) = ctx.inferred_type(&name) {
                    let alias = ctx.declare_var_typed(&name, ty);
                    fragments.push(declare(alias, ty));
                }
            }
        }

        // Shell code assigning variables that Amber declares later must
        // assign the Amber variables: declare them first.
        for name in shell_assigned_names(command) {
            if ctx.resolve_var(&name).is_none()
                && (later.contains(&name) || ctx.current_function().is_some())
                && let Some(ty) = ctx.inferred_type(&name)
            {
                let alias = ctx.declare_var_typed(&name, ty);
                fragments.push(declare(alias, ty));
            }
        }

        // In a function that returns its output, `echo x; return` is a single
        // `return x`.
        if skip_next_return {
            skip_next_return = false;
            if is_plain_return(command) {
                continue;
            }
        }
        if ctx.echo_return().is_some() {
            if is_echo(command) {
                skip_next_return = true;
            } else if is_plain_return(command) {
                let empty = match ctx.echo_return() {
                    Some(VarType::Int) => "0",
                    _ => "\"\"",
                };
                fragments.push(FragmentKind::raw(format!("return {empty}")));
                continue;
            }
        }

        // The status of a function that never fails in Amber is unknown:
        // when the next statement reads `$?`, keep the function in Bash.
        if let Command::Simple(simple) = command
            && let Some(name) = simple.words.first()
            && ctx.resolve_function(name).is_some_and(|sig| !sig.failable)
            && commands.get(index + 1).is_some_and(reads_exit_status)
        {
            ctx.record_shell_call(name);
        }

        ctx.set_outer_refs(Rc::new(later));
        ctx.set_status_zero(index > 0 && status_is_zero(&commands[index - 1]));

        // `${PIPESTATUS[@]}` describes the pipeline right before it, so both
        // run as one shell statement.
        if let Some(next) = commands.get(index + 1)
            && next
                .own_words()
                .iter()
                .any(|word| word.contains("PIPESTATUS"))
        {
            let group = Command::Group(vec![command.clone(), next.clone()]);
            fragments.push(FragmentKind::raw(statement_from_command(&group, ctx)));
            skip_merged = true;
            continue;
        }
        // Amber does not track the status of native compound commands. The
        // status of a final `a && b` list is the exit status of the script.
        let is_script_end = ctx.current_function().is_none()
            && outer_refs.is_empty()
            && index + 1 == commands.len()
            && ctx.echo_return().is_none()
            && matches!(command, Command::Connection(connection)
                if connection.op == Connector::And
                    || (connection.op == Connector::Or && !always_succeeds(&connection.right)));
        if (is_script_end || commands.get(index + 1).is_some_and(reads_exit_status))
            && sets_status_natively(command)
            && !status_is_zero(command)
        {
            fragments.push(FragmentKind::raw(statement_from_command(command, ctx)));
            continue;
        }

        let tail_return = return_tail && index + 1 == commands.len();
        fragments.extend(render_command(command, ctx, tail_return));
    }

    ctx.set_outer_refs(outer_refs);
    fragments
}

/// `if c; then x=a; else x=b; fi` declares `x` itself (as a ternary).
fn renders_as_ternary_assignment(command: &Command, ctx: &RenderContext) -> bool {
    let Command::If(if_cmd) = command else {
        return false;
    };
    let mut scratch = ctx.with_child_scope();
    ctx.echo_return().is_none() && render_if_ternary_assignment(if_cmd, &mut scratch).is_some()
}

/// Commands that set `$?` to zero: `echo`, `:` and assignments without
/// command substitutions.
fn always_succeeds(command: &Command) -> bool {
    let Command::Simple(simple) = command else {
        return false;
    };
    let Some(first) = simple.words.first() else {
        return false;
    };
    // Declarations succeed even when a command substitution fails.
    if matches!(
        first.as_str(),
        "local" | "declare" | "typeset" | "export" | "readonly"
    ) && !simple
        .words
        .iter()
        .any(|word| has_unquoted_redirection(word))
    {
        return true;
    }
    if simple.words.iter().any(|word| {
        word.contains('`')
            || word.replace("$((", "").contains("$(")
            || has_unquoted_redirection(word)
    }) {
        return false;
    }
    matches!(first.as_str(), "echo" | ":" | "true")
        || simple.words.iter().all(|word| {
            word.split_once('=').is_some_and(|(name, _)| {
                is_identifier(name.trim_end_matches('+').split('[').next().unwrap_or(""))
            })
        })
}

/// True when `$?` is certainly zero after the command.
fn status_is_zero(command: &Command) -> bool {
    let tail_is_zero = |body: &[Command]| body.last().is_none_or(status_is_zero);
    match command {
        Command::If(if_cmd) => {
            tail_is_zero(&if_cmd.then_body) && if_cmd.else_body.as_deref().is_none_or(tail_is_zero)
        }
        Command::While(while_cmd) => tail_is_zero(&while_cmd.body),
        Command::For(for_cmd) => tail_is_zero(&for_cmd.body),
        Command::CStyleFor(for_cmd) => tail_is_zero(&for_cmd.body),
        Command::Case(case_cmd) => case_cmd
            .clauses
            .iter()
            .all(|clause| tail_is_zero(&clause.body)),
        Command::Group(body) => tail_is_zero(body),
        _ => always_succeeds(command),
    }
}

/// Commands that may be rendered as Amber code that does not update `status()`.
fn sets_status_natively(command: &Command) -> bool {
    match command {
        Command::Connection(connection) => connection.op != Connector::Pipe,
        Command::If(_)
        | Command::While(_)
        | Command::For(_)
        | Command::CStyleFor(_)
        | Command::Case(_)
        | Command::Group(_)
        | Command::Arithmetic(_) => true,
        // `let` fails when the last expression is zero.
        Command::Simple(simple) => simple.words.first().is_some_and(|word| word == "let"),
        _ => false,
    }
}

fn reads_exit_status(command: &Command) -> bool {
    // A bare `exit` or `return` uses the status of the previous command.
    if let Command::Simple(simple) = command
        && let [word] = simple.words.as_slice()
        && (word == "exit" || word == "return")
    {
        return true;
    }
    let mut found = false;
    command.walk(&mut |inner| {
        if inner
            .own_words()
            .iter()
            .any(|word| word.contains("$?") || word.contains("${?}"))
        {
            found = true;
        }
    });
    found
}

fn is_exit_command(command: &Command) -> bool {
    matches!(command, Command::Simple(simple) if simple.words.first().is_some_and(|w| w == "exit"))
}

fn is_block_command(command: &Command) -> bool {
    matches!(
        command,
        Command::If(_)
            | Command::While(_)
            | Command::For(_)
            | Command::CStyleFor(_)
            | Command::Case(_)
            | Command::Connection(_)
    )
}

/// Variables read by a loop condition must be declared before the loop.
fn loop_condition_refs(command: &Command) -> HashSet<String> {
    match command {
        Command::While(while_cmd) => {
            referenced_names(std::slice::from_ref(while_cmd.condition.as_ref()))
        }
        _ => HashSet::new(),
    }
}

fn is_echo(command: &Command) -> bool {
    matches!(command, Command::Simple(simple) if simple.words.first().is_some_and(|w| w == "echo"))
}

fn is_plain_return(command: &Command) -> bool {
    matches!(command, Command::Simple(simple)
        if simple.words.first().is_some_and(|word| word == "return")
            && (simple.words.len() == 1 || (simple.words.len() == 2 && simple.words[1] == "0")))
}

/// Renders a condition. Conditions that Amber cannot express run as a shell
/// command first; the condition then checks its exit status.
struct Condition {
    setup: Option<String>,
    expr: String,
    /// False when the condition runs as shell code.
    native: bool,
}

fn render_condition(command: &Command, ctx: &RenderContext, negate: bool) -> Condition {
    if let Some(expr) = render_condition_expr(command, ctx) {
        let expr = if negate {
            format!("not ({expr})")
        } else {
            expr
        };
        return Condition {
            setup: None,
            expr,
            native: true,
        };
    }
    if let Command::Not(inner) = command {
        return render_condition(inner, ctx, !negate);
    }
    if let Command::Simple(simple) = command
        && let [bang, rest @ ..] = simple.words.as_slice()
        && bang == "!"
        && !rest.is_empty()
    {
        let inner = Command::Simple(SimpleCommand {
            words: rest.to_vec(),
        });
        return render_condition(&inner, ctx, !negate);
    }

    let op = if negate { "!=" } else { "==" };
    // A failable Amber function reports its status like a command.
    if let Command::Simple(simple) = command
        && let Some(sig) = simple
            .words
            .first()
            .and_then(|name| ctx.resolve_function(name))
        && sig.failable
        && sig.status_known
        && let Some(call) = render_simple_function_call_expr(simple, ctx)
    {
        return Condition {
            setup: Some(format!("trust {call}")),
            expr: format!("status() {op} 0"),
            native: true,
        };
    }
    Condition {
        setup: Some(command_literal_from_command(command, ctx)),
        expr: format!("status() {op} 0"),
        native: false,
    }
}

fn render_block(commands: &[Command], ctx: &mut RenderContext, tail_return: bool) -> BlockFragment {
    let mut child = ctx.with_child_scope();
    let block = BlockFragment::new(render_commands(commands, &mut child, tail_return), true);
    ctx.merge_from_child(child);
    block
}

fn render_command(
    command: &Command,
    ctx: &mut RenderContext,
    tail_return: bool,
) -> Vec<FragmentKind> {
    match command {
        Command::If(if_cmd) => {
            if ctx.echo_return().is_none()
                && let Some(ternary_assignment) = render_if_ternary_assignment(if_cmd, ctx)
            {
                return vec![FragmentKind::raw(ternary_assignment)];
            }

            let condition = render_condition(&if_cmd.condition, ctx, false);
            let then_body = render_block(&if_cmd.then_body, ctx, tail_return);
            let else_body = if_cmd
                .else_body
                .as_ref()
                .map(|body| render_block(body, ctx, tail_return));

            let mut fragments = Vec::new();
            if let Some(setup) = condition.setup {
                fragments.push(FragmentKind::raw(setup));
            }
            fragments.push(
                IfFragment {
                    condition: condition.expr,
                    then_body,
                    else_body,
                }
                .to_frag(),
            );
            fragments
        }
        Command::While(while_cmd) => {
            let condition = render_condition(&while_cmd.condition, ctx, while_cmd.until);
            let mut loop_ctx = ctx.with_child_scope();
            let mut body = Vec::new();
            let while_condition = match condition.setup {
                None => condition.expr,
                Some(setup) => {
                    // Evaluate the shell condition at the top of each iteration
                    // and leave the loop once it no longer holds.
                    let exit_condition = match condition.expr.as_str() {
                        "status() == 0" => "status() != 0".to_string(),
                        "status() != 0" => "status() == 0".to_string(),
                        expr => format!("not ({expr})"),
                    };
                    body.push(FragmentKind::raw(setup));
                    body.push(FragmentKind::raw(format!(
                        "if {exit_condition} {{ break }}"
                    )));
                    "true".to_string()
                }
            };
            body.extend(render_commands(&while_cmd.body, &mut loop_ctx, false));
            ctx.merge_from_child(loop_ctx);
            vec![
                WhileFragment {
                    condition: while_condition,
                    body: BlockFragment::new(body, true),
                }
                .to_frag(),
            ]
        }
        Command::For(for_cmd) => {
            // A loop variable that has to stay a shell variable.
            if for_cmd.select || ctx.inferred_type(&for_cmd.variable).is_none() {
                return vec![FragmentKind::raw(statement_from_command(command, ctx))];
            }
            let Some((items, element)) = render_for_items(&for_cmd.items, ctx) else {
                return vec![FragmentKind::raw(statement_from_command(command, ctx))];
            };

            let mut fragments = Vec::new();
            // Bash keeps the loop variable after the loop: assign it to a
            // variable declared outside of the loop.
            let outer = if ctx.outer_refs().contains(&for_cmd.variable)
                && let Some(ty) = ctx.inferred_type(&for_cmd.variable)
            {
                let alias = match ctx.resolve_var(&for_cmd.variable) {
                    Some(alias) => alias,
                    None => {
                        let alias = ctx.declare_var_typed(&for_cmd.variable, ty);
                        fragments.push(declare(alias.clone(), ty));
                        alias
                    }
                };
                Some(alias)
            } else {
                None
            };

            let mut loop_ctx = ctx.with_child_scope();
            let mut body = Vec::new();
            let var_name = match &outer {
                Some(outer) => {
                    let item = loop_ctx.declare_local_var(&format!("{}_item", for_cmd.variable));
                    loop_ctx.set_alias_type(&item, element);
                    let value = word::TypedExpr::new(item.clone(), element)
                        .coerce(loop_ctx.alias_type(outer))
                        .unwrap_or_else(|| item.clone());
                    body.push(
                        VarStmtFragment {
                            name: outer.clone(),
                            value,
                            is_reassignment: true,
                        }
                        .to_frag(),
                    );
                    item
                }
                None => {
                    let alias = loop_ctx.declare_local_var(&for_cmd.variable);
                    loop_ctx.set_alias_type(&alias, element);
                    alias
                }
            };
            body.extend(render_commands(&for_cmd.body, &mut loop_ctx, false));
            ctx.merge_from_child(loop_ctx);

            fragments.push(
                ForFragment {
                    variable: var_name,
                    items,
                    body: BlockFragment::new(body, true),
                }
                .to_frag(),
            );
            fragments
        }
        Command::CStyleFor(for_cmd) => {
            // A range cannot leave the final value in the counter.
            let range = parse_c_style_for_range(for_cmd)
                .filter(|spec| !ctx.outer_refs().contains(&spec.variable));
            if let Some(spec) = range {
                let mut loop_ctx = ctx.with_child_scope();
                let var_name = loop_ctx.declare_local_var(&spec.variable);
                loop_ctx.set_alias_type(&var_name, VarType::Int);
                let range_op = if spec.inclusive { "..=" } else { ".." };
                let items = format!("{}{range_op}{}", spec.start, spec.end);
                let body =
                    BlockFragment::new(render_commands(&for_cmd.body, &mut loop_ctx, false), true);
                ctx.merge_from_child(loop_ctx);

                return vec![
                    ForFragment {
                        variable: var_name,
                        items,
                        body,
                    }
                    .to_frag(),
                ];
            }
            if let Some(fragments) = render_c_style_while(for_cmd, ctx, render_commands) {
                return fragments;
            }
            vec![FragmentKind::raw(statement_from_command(command, ctx))]
        }
        Command::Arithmetic(arith) => {
            // `((x++))` fails when the value is zero, which stops a script
            // running with `set -e`.
            if ctx.errexit() {
                return vec![FragmentKind::raw(statement_from_command(command, ctx))];
            }
            if let Some(fragment) = render_arithmetic_assignment(&arith.expression, ctx) {
                return vec![fragment];
            }
            vec![FragmentKind::raw(statement_from_command(command, ctx))]
        }
        Command::Redirect(inner, redirections) => {
            if let Some(fragments) = render_while_read(inner, redirections, ctx) {
                return fragments;
            }
            vec![FragmentKind::raw(statement_from_command(command, ctx))]
        }
        Command::Subshell(_) | Command::Not(_) => {
            vec![FragmentKind::raw(statement_from_command(command, ctx))]
        }
        Command::Background(_) => {
            vec![FragmentKind::raw(command_literal_from_command(
                command, ctx,
            ))]
        }
        Command::Case(case_cmd) => {
            vec![render_case(case_cmd, ctx, tail_return, render_commands)]
        }
        Command::Function(function) => {
            vec![render_function(function, ctx, render_commands)]
        }
        Command::Group(body) => render_commands(body, ctx, tail_return),
        Command::Simple(simple) => {
            if tail_return && let Some(expr) = render_tail_return_expr(simple, ctx) {
                return vec![FragmentKind::raw(format!("return {expr}"))];
            }
            render_simple(simple, ctx).into_iter().collect()
        }
        Command::Connection(connection) => render_connection(command, connection, ctx),
    }
}

/// `while read -r line; do ...; done < file` iterates over the lines of the
/// file: `for line in lines(file)`.
fn render_while_read(
    inner: &Command,
    redirections: &[String],
    ctx: &mut RenderContext,
) -> Option<Vec<FragmentKind>> {
    let Command::While(while_cmd) = inner else {
        return None;
    };
    let [redirection] = redirections else {
        return None;
    };
    let file = redirection.strip_prefix('<')?.trim_start();
    if while_cmd.until || file.starts_with(['<', '(', '&']) {
        return None;
    }
    let Command::Simple(condition) = while_cmd.condition.as_ref() else {
        return None;
    };
    let (keep_whitespace, words) = match condition.words.split_first()? {
        (first, rest) if first == "IFS=" => (true, rest),
        _ => (false, condition.words.as_slice()),
    };
    let [read, flag, variable] = words else {
        return None;
    };
    if read != "read" || flag != "-r" || !syntax::is_identifier(variable) {
        return None;
    }
    // A loop left with `break` keeps the last value read for later commands.
    let breaks = while_cmd.body.iter().any(|command| {
        let mut found = false;
        command.walk(&mut |inner| {
            if matches!(inner, Command::Simple(simple) if simple.words.first().is_some_and(|w| w == "break"))
            {
                found = true;
            }
        });
        found
    });
    if breaks && ctx.outer_refs().contains(variable.as_str()) {
        return None;
    }
    let path = word::arg_to_text(file, ctx)?;

    let mut loop_ctx = ctx.with_child_scope();
    let mut body = Vec::new();
    let loop_var = if keep_whitespace {
        loop_ctx.declare_local_var(variable)
    } else {
        // `read` strips leading and trailing whitespace.
        let raw_line = loop_ctx.declare_local_var(&format!("raw_{variable}"));
        let alias = loop_ctx.declare_local_var(variable);
        ctx.import("std/text", "trim");
        body.push(
            VarStmtFragment {
                name: alias,
                value: format!("trim({raw_line})"),
                is_reassignment: false,
            }
            .to_frag(),
        );
        raw_line
    };
    let alias = loop_ctx.resolve_var(variable)?;
    loop_ctx.set_alias_type(&alias, VarType::Text);
    body.extend(render_commands(&while_cmd.body, &mut loop_ctx, false));
    ctx.merge_from_child(loop_ctx);

    Some(vec![
        ForFragment {
            variable: loop_var,
            items: format!("trust lines({path})"),
            body: BlockFragment::new(body, true),
        }
        .to_frag(),
    ])
}

/// Renders `a && b`, `a || b` and `a && b || c`.
fn render_connection(
    command: &Command,
    connection: &Connection,
    ctx: &mut RenderContext,
) -> Vec<FragmentKind> {
    if let Some(rendered) = render_echo_ternary_connection(connection, ctx) {
        return vec![FragmentKind::raw(rendered)];
    }

    if connection.op == Connector::Pipe {
        return vec![FragmentKind::raw(statement_from_command(command, ctx))];
    }

    // `cond && a || b` with a native condition becomes `if cond { a } else { b }`.
    if connection.op == Connector::Or
        && let Command::Connection(inner) = connection.left.as_ref()
        && inner.op == Connector::And
        && !matches!(inner.right.as_ref(), Command::Connection(_))
        && !matches!(connection.right.as_ref(), Command::Connection(_))
        && never_fails(&inner.right)
        && let Some(condition) = render_condition_expr(&inner.left, ctx)
    {
        let then_body = render_block(std::slice::from_ref(inner.right.as_ref()), ctx, false);
        let else_body = render_block(std::slice::from_ref(connection.right.as_ref()), ctx, false);
        return vec![
            IfFragment {
                condition,
                then_body,
                else_body: Some(else_body),
            }
            .to_frag(),
        ];
    }

    if matches!(connection.right.as_ref(), Command::Connection(_)) {
        return vec![FragmentKind::raw(command_literal_from_command(
            command, ctx,
        ))];
    }

    let negate = connection.op == Connector::Or;
    let condition = render_condition(&connection.left, ctx, negate);
    // Keep plain shell code (and its exit status) unless the condition is
    // native or the command needs Amber (function calls, returned output).
    if !condition.native && !needs_amber(&connection.right, ctx) && ctx.echo_return().is_none() {
        return vec![FragmentKind::raw(command_literal_from_command(
            command, ctx,
        ))];
    }

    let then_body = render_block(std::slice::from_ref(connection.right.as_ref()), ctx, false);
    let mut fragments = Vec::new();
    if let Some(setup) = condition.setup {
        fragments.push(FragmentKind::raw(setup));
    }
    fragments.push(
        IfFragment {
            condition: condition.expr,
            then_body,
            else_body: None,
        }
        .to_frag(),
    );
    fragments
}

/// Commands that cannot fail (so `a && b || c` behaves like an if/else).
fn never_fails(command: &Command) -> bool {
    let Command::Simple(simple) = command else {
        return false;
    };
    let Some(first) = simple.words.first() else {
        return false;
    };
    first == "echo"
        || first == ":"
        || first == "true"
        || (simple.words.len() == 1
            && first
                .split_once('=')
                .is_some_and(|(name, _)| syntax::is_identifier(name)))
}

/// True when the command calls a function translated to Amber (such calls
/// cannot run inside a shell command literal).
fn needs_amber(command: &Command, ctx: &RenderContext) -> bool {
    let mut found = false;
    command.walk(&mut |inner| {
        if let Command::Simple(simple) = inner
            && let Some(sig) = simple
                .words
                .first()
                .and_then(|name| ctx.resolve_function(name))
            && sig.render_mode != context::FunctionRenderMode::FullFallback
        {
            found = true;
        }
    });
    found
}
