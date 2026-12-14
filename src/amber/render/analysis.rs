use std::collections::HashSet;

use crate::bash::ast::*;

use super::syntax::is_identifier;
use super::types::arithmetic_assignment_target;

/// Names of variables assigned (without `local`) by the commands, including
/// assignments nested in compound commands but not in function definitions or
/// subshells. Returned in order of first appearance.
pub(super) fn assigned_names(commands: &[Command]) -> Vec<String> {
    let mut names = Vec::new();
    for command in commands {
        collect_assigned_names(command, &mut names);
    }
    names
}

fn collect_assigned_names(command: &Command, out: &mut Vec<String>) {
    let mut push = |name: &str| {
        if !out.iter().any(|existing| existing == name) {
            out.push(name.to_string());
        }
    };

    match command {
        Command::Simple(simple) => {
            if let Some(name) = simple
                .words
                .first()
                .and_then(|word| word.split_once('='))
                .map(|(name, _)| name)
                .filter(|name| is_identifier(name))
            {
                push(name);
            }
        }
        Command::Arithmetic(arith) => {
            if let Some(name) = arithmetic_assignment_target(&arith.expression) {
                push(&name);
            }
        }
        Command::Function(_) | Command::Subshell(_) | Command::Background(_) => {}
        _ => {
            for child in command.children() {
                collect_assigned_names(child, out);
            }
        }
    }
}

/// Names of all variables referenced by the commands (`$name`, `${name...}`
/// and bare names inside arithmetic), including function bodies.
pub(super) fn referenced_names(commands: &[Command]) -> HashSet<String> {
    let mut names = HashSet::new();
    for command in commands {
        command.walk(&mut |inner| {
            let arithmetic = matches!(inner, Command::Arithmetic(_) | Command::CStyleFor(_));
            for word in inner.own_words() {
                collect_referenced_names(word, arithmetic, &mut names);
            }
        });
    }
    names
}

fn collect_referenced_names(text: &str, arithmetic: bool, out: &mut HashSet<String>) {
    let chars: Vec<char> = text.chars().collect();
    let mut i = 0usize;
    let mut in_arith = 0usize;
    while i < chars.len() {
        let ch = chars[i];
        if ch == '$' && chars.get(i + 1) == Some(&'(') && chars.get(i + 2) == Some(&'(') {
            in_arith += 1;
            i += 3;
            continue;
        }
        if ch == ')' && chars.get(i + 1) == Some(&')') && in_arith > 0 {
            in_arith -= 1;
            i += 2;
            continue;
        }
        if ch == '$' {
            let mut start = i + 1;
            if chars.get(start) == Some(&'{') {
                start += 1;
                if matches!(chars.get(start), Some('#' | '!')) {
                    start += 1;
                }
            }
            let mut end = start;
            while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_') {
                end += 1;
            }
            let name: String = chars[start..end].iter().collect();
            if is_identifier(&name) {
                out.insert(name);
            }
            i = end.max(i + 1);
            continue;
        }
        if (arithmetic || in_arith > 0) && (ch.is_ascii_alphabetic() || ch == '_') {
            let mut end = i + 1;
            while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_') {
                end += 1;
            }
            out.insert(chars[i..end].iter().collect());
            i = end;
            continue;
        }
        i += 1;
    }
}
