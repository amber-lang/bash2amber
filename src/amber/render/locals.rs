//! Bash `local` variables live until the function returns, wherever they are
//! declared. Amber `let` variables live until the end of their block. A
//! repeated `local x` (in a loop, in a nested block, or twice in a row) is the
//! same variable in Bash, but rendering every `local` as a new `let` would
//! create a new, block-scoped Amber variable each time.
//!
//! This pass rewrites the Bash program, keeping its meaning, so that every
//! function-local variable has one declaration:
//!
//! - a `local x=v` that runs while `x` is certainly already local in the
//!   function becomes the assignment `x=v`, and a repeated `local x` (which
//!   keeps the value) becomes `:`;
//! - a variable first declared inside a nested block is declared (empty) at
//!   the top level of the function, just before that block, when nothing
//!   could observe the difference.

use std::collections::{HashMap, HashSet};

use crate::bash::ast::*;

use super::analysis::{own_names, word_referenced_names};
use super::syntax::is_identifier;

pub(super) fn normalize_function_locals(program: &Program) -> Program {
    let mut program = program.clone();
    let count = count_functions(&program.statements);
    for index in 0..count {
        let outside = names_outside_function(&program, index);
        with_function_mut(&mut program.statements, index, &mut |body| {
            normalize_body(body, &outside);
        });
    }
    program
}

fn count_functions(commands: &[Command]) -> usize {
    let mut count = 0;
    for command in commands {
        command.walk(&mut |inner| {
            if matches!(inner, Command::Function(_)) {
                count += 1;
            }
        });
    }
    count
}

/// Calls `apply` on the body of the `index`-th function (in `walk` order).
fn with_function_mut(
    commands: &mut [Command],
    index: usize,
    apply: &mut dyn FnMut(&mut Vec<Command>),
) {
    fn visit(
        command: &mut Command,
        counter: &mut usize,
        index: usize,
        apply: &mut dyn FnMut(&mut Vec<Command>),
    ) -> bool {
        if let Command::Function(function) = command {
            if *counter == index {
                apply(&mut function.body);
                return true;
            }
            *counter += 1;
        }
        for body in command.bodies_mut() {
            for child in body.iter_mut() {
                if visit(child, counter, index, apply) {
                    return true;
                }
            }
        }
        false
    }
    let mut counter = 0;
    for command in commands {
        if visit(command, &mut counter, index, apply) {
            return;
        }
    }
}

/// Variables used anywhere except in the body of the `index`-th function.
fn names_outside_function(program: &Program, index: usize) -> HashSet<String> {
    let mut rest = program.clone();
    with_function_mut(&mut rest.statements, index, &mut |body| body.clear());
    let mut names = HashSet::new();
    for command in &rest.statements {
        command.walk(&mut |inner| {
            names.extend(own_names(inner));
            if let Some(words) = declaration_args(inner) {
                names.extend(words.iter().map(|word| declared_name(word).to_string()));
            }
        });
    }
    names
}

/// A `local name[=value]` declaring a single variable without options.
struct LocalDecl<'a> {
    name: &'a str,
    value: Option<&'a str>,
}

fn simple_local(command: &Command) -> Option<LocalDecl<'_>> {
    let Command::Simple(simple) = command else {
        return None;
    };
    let [first, word] = simple.words.as_slice() else {
        return None;
    };
    if first != "local" {
        return None;
    }
    let (name, value) = match word.split_once('=') {
        Some((name, value)) => (name, Some(value)),
        None => (word.as_str(), None),
    };
    is_identifier(name).then_some(LocalDecl { name, value })
}

/// Arguments of builtins that declare or remove variables.
fn declaration_args(command: &Command) -> Option<&[String]> {
    let Command::Simple(simple) = command else {
        return None;
    };
    let (first, args) = simple.words.split_first()?;
    matches!(
        first.as_str(),
        "local" | "declare" | "typeset" | "readonly" | "export" | "unset"
    )
    .then_some(args)
}

fn declared_name(word: &str) -> &str {
    let name = word.split_once('=').map(|(name, _)| name).unwrap_or(word);
    name.trim_end_matches('+')
}

/// `$(...)` or backticks: `local x=$(cmd)` succeeds even when `cmd` fails,
/// while `x=$(cmd)` has the status of `cmd`, so it is not rewritten.
fn has_command_substitution(value: &str) -> bool {
    value.contains('`')
        || value
            .match_indices("$(")
            .any(|(index, _)| !value[index + 2..].starts_with('('))
}

#[derive(Default)]
struct BodyInfo {
    /// Whether the first event for a variable is a use (`false`) or a nested
    /// `local` declaration (`true`). Top-level declarations are recorded as
    /// uses: they need no hoisting.
    first_event: HashMap<String, bool>,
    /// Variables declared or removed in a way this pass does not handle.
    unsupported: HashSet<String>,
    /// Variables with a declaration that cannot be rewritten, so they cannot
    /// be hoisted either.
    substituted: HashSet<String>,
    /// The body runs code that can touch any variable (`eval`, `source`).
    opaque: bool,
}

impl BodyInfo {
    fn used(&mut self, name: String) {
        self.first_event.entry(name).or_insert(false);
    }

    fn scan(&mut self, command: &Command, depth: usize, unsafe_context: bool) {
        match command {
            Command::Function(_) => {}
            Command::Simple(simple) => {
                if simple
                    .words
                    .first()
                    .is_some_and(|word| matches!(word.as_str(), "eval" | "source" | "."))
                {
                    self.opaque = true;
                }
                if let Some(decl) = simple_local(command) {
                    // `local x=$x` reads the outer `x` before declaring.
                    for name in decl.value.map(word_referenced_names).unwrap_or_default() {
                        self.used(name);
                    }
                    if unsafe_context {
                        self.unsupported.insert(decl.name.to_string());
                    }
                    if decl.value.is_some_and(has_command_substitution) {
                        self.substituted.insert(decl.name.to_string());
                    }
                    if depth == 0 {
                        self.used(decl.name.to_string());
                    } else {
                        self.first_event
                            .entry(decl.name.to_string())
                            .or_insert(true);
                    }
                    return;
                }
                if let Some(args) = declaration_args(command) {
                    for word in args.iter().filter(|word| !word.starts_with('-')) {
                        self.unsupported.insert(declared_name(word).to_string());
                    }
                }
                for name in own_names(command) {
                    self.used(name);
                }
            }
            _ => {
                for name in own_names(command) {
                    self.used(name);
                }
                // Conditions, pipelines and subshells cannot hold a hoisted or
                // rewritten declaration.
                let child_unsafe = unsafe_context
                    || matches!(
                        command,
                        Command::Connection(_)
                            | Command::Subshell(_)
                            | Command::Background(_)
                            | Command::Not(_)
                    );
                let bodies: Vec<&Command> = match command {
                    Command::If(if_cmd) => {
                        self.scan(&if_cmd.condition, depth + 1, true);
                        if_cmd
                            .then_body
                            .iter()
                            .chain(if_cmd.else_body.iter().flatten())
                            .collect()
                    }
                    Command::While(while_cmd) => {
                        self.scan(&while_cmd.condition, depth + 1, true);
                        while_cmd.body.iter().collect()
                    }
                    _ => command.children(),
                };
                for child in bodies {
                    self.scan(child, depth + 1, child_unsafe);
                }
            }
        }
    }
}

fn normalize_body(body: &mut Vec<Command>, outside: &HashSet<String>) {
    let mut info = BodyInfo::default();
    for command in body.iter() {
        info.scan(command, 0, false);
    }
    if info.opaque {
        return;
    }
    let hoisted: HashSet<String> = info
        .first_event
        .iter()
        .filter(|(name, nested_decl)| {
            **nested_decl
                && !info.unsupported.contains(*name)
                && !info.substituted.contains(*name)
                && !outside.contains(*name)
                // Upper-case names may come from the environment.
                && name.chars().any(|c| c.is_ascii_lowercase())
        })
        .map(|(name, _)| name.clone())
        .collect();
    // A variable only used in the block declaring it needs no hoisting.
    let hoisted: HashSet<String> = hoisted
        .into_iter()
        .filter(|name| {
            let Some(first) = body
                .iter()
                .position(|command| nested_locals(command).contains(name))
            else {
                return false;
            };
            body[first + 1..]
                .iter()
                .any(|command| uses_name(command, name))
        })
        .collect();

    let mut declared = HashSet::new();
    let mut index = 0;
    while index < body.len() {
        if !matches!(body[index], Command::Simple(_)) {
            let mut names: Vec<String> = nested_locals(&body[index])
                .into_iter()
                .filter(|name| hoisted.contains(name) && !declared.contains(name))
                .collect();
            names.sort();
            names.dedup();
            for name in names {
                body.insert(
                    index,
                    Command::Simple(SimpleCommand {
                        words: vec!["local".to_string(), name.clone()],
                    }),
                );
                declared.insert(name);
                index += 1;
            }
        }
        index += 1;
    }
    rewrite_list(body, HashSet::new(), &info.unsupported);
}

/// True when the command reads, assigns or declares the variable.
fn uses_name(command: &Command, name: &str) -> bool {
    let mut found = false;
    command.walk(&mut |inner| {
        found = found
            || own_names(inner).contains(name)
            || declaration_args(inner)
                .is_some_and(|args| args.iter().any(|word| declared_name(word) == name));
    });
    found
}

/// Names declared by `local` inside a compound command.
fn nested_locals(command: &Command) -> Vec<String> {
    let mut names = Vec::new();
    for child in command.children() {
        if matches!(child, Command::Function(_)) {
            continue;
        }
        if let Some(decl) = simple_local(child) {
            names.push(decl.name.to_string());
        }
        names.extend(nested_locals(child));
    }
    names
}

/// Rewrites the declarations of variables that are already local. `active`
/// holds the variables certainly local when the list starts.
fn rewrite_list(
    body: &mut Vec<Command>,
    mut active: HashSet<String>,
    unsupported: &HashSet<String>,
) {
    let mut index = 0;
    while index < body.len() {
        let Some(decl) = simple_local(&body[index]) else {
            if !matches!(
                body[index],
                Command::Function(_)
                    | Command::Subshell(_)
                    | Command::Background(_)
                    | Command::Not(_)
            ) {
                for inner in body[index].bodies_mut() {
                    rewrite_list(inner, active.clone(), unsupported);
                }
            }
            index += 1;
            continue;
        };
        let name = decl.name.to_string();
        if !active.contains(&name) {
            if !unsupported.contains(&name) {
                active.insert(name);
            }
            index += 1;
            continue;
        }
        match decl.value {
            Some(value) if has_command_substitution(value) => {}
            Some(value) => {
                body[index] = Command::Simple(SimpleCommand {
                    words: vec![format!("{name}={value}")],
                });
            }
            // Re-declaring keeps the value: only the status (0) remains, and
            // it matters only when the next command reads it.
            None => {
                let status_read = body
                    .get(index + 1)
                    .is_none_or(|next| next.own_words().iter().any(|word| word.contains("$?")));
                if !status_read {
                    body.remove(index);
                    continue;
                }
                body[index] = Command::Simple(SimpleCommand {
                    words: vec![":".to_string()],
                });
            }
        }
        index += 1;
    }
}
