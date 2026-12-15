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
            // Leading assignments, including `name+=value`.
            for word in &simple.words {
                let Some((name, _)) = word.split_once('=') else {
                    break;
                };
                let name = name.trim_end_matches('+');
                if !is_identifier(name) {
                    break;
                }
                push(name);
            }
        }
        Command::Arithmetic(arith) => {
            if let Some(name) = arithmetic_assignment_target(&arith.expression) {
                push(&name);
            }
        }
        Command::Function(_) | Command::Subshell(_) | Command::Background(_) => {}
        Command::For(for_cmd) => {
            push(&for_cmd.variable);
            for child in &for_cmd.body {
                collect_assigned_names(child, out);
            }
        }
        Command::CStyleFor(for_cmd) => {
            for part in for_cmd.init.split(',') {
                if let Some(name) = arithmetic_assignment_target(part) {
                    push(&name);
                }
            }
            for child in &for_cmd.body {
                collect_assigned_names(child, out);
            }
        }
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

/// Variables read or assigned by the words of this command itself (not by
/// its sub-commands).
pub(super) fn own_names(command: &Command) -> HashSet<String> {
    let mut names = HashSet::new();
    let arithmetic = matches!(command, Command::Arithmetic(_) | Command::CStyleFor(_));
    for word in command.own_words() {
        collect_referenced_names(word, arithmetic, &mut names);
    }
    match command {
        Command::Simple(_) | Command::Arithmetic(_) => {
            names.extend(assigned_names(std::slice::from_ref(command)));
            names.extend(shell_assigned_names(command));
        }
        Command::For(for_cmd) => {
            names.insert(for_cmd.variable.clone());
        }
        _ => {}
    }
    names
}

/// Variables referenced in a single word (`$name`, `${name}`, `$((name))`).
pub(super) fn word_referenced_names(word: &str) -> HashSet<String> {
    let mut names = HashSet::new();
    collect_referenced_names(word, false, &mut names);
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

/// Variables whose value is carried from one iteration of a loop to the next
/// (or that may be read before the loop assigns them): they must be declared
/// before the loop. Variables assigned unconditionally at the start of the
/// body before any use are not carried.
pub(super) fn loop_carried_names(command: &Command) -> HashSet<String> {
    let (body, own_variable) = match command {
        Command::While(while_cmd) => (&while_cmd.body, None),
        Command::For(for_cmd) => (&for_cmd.body, Some(for_cmd.variable.as_str())),
        Command::CStyleFor(for_cmd) => (&for_cmd.body, None),
        _ => return HashSet::new(),
    };
    let referenced = referenced_names(std::slice::from_ref(command));
    let mut definite: HashSet<String> = HashSet::new();
    let mut seen: HashSet<String> = HashSet::new();
    for statement in body {
        let reads = referenced_names(std::slice::from_ref(statement));
        // Nested loops assign their own loop variables before using them.
        match statement {
            Command::For(for_cmd) if !seen.contains(&for_cmd.variable) => {
                definite.insert(for_cmd.variable.clone());
            }
            Command::CStyleFor(for_cmd) => {
                for part in for_cmd.init.split(',') {
                    if let Some(name) = arithmetic_assignment_target(part)
                        && !seen.contains(&name)
                    {
                        definite.insert(name);
                    }
                }
            }
            _ => {}
        }
        if let Command::Simple(simple) = statement {
            for word in &simple.words {
                let Some((name, _)) = word.split_once('=') else {
                    break;
                };
                if name.ends_with('+') || !is_identifier(name) {
                    break;
                }
                if !seen.contains(name) {
                    definite.insert(name.to_string());
                }
            }
        }
        seen.extend(reads);
    }
    assigned_names(body)
        .into_iter()
        .filter(|name| Some(name.as_str()) != own_variable)
        .filter(|name| referenced.contains(name) && !definite.contains(name))
        .collect()
}

/// Variables that shell code may assign without an assignment word:
/// targets of `read`, `mapfile`/`readarray` and `printf -v`, and (inside
/// `&&`/`||` lists, which often run as shell code) declarations and
/// assignments.
pub(super) fn shell_assigned_names(command: &Command) -> Vec<String> {
    let mut names = Vec::new();
    collect_shell_assigned(command, false, &mut names);
    names
}

fn collect_shell_assigned(command: &Command, in_list: bool, out: &mut Vec<String>) {
    let mut push = |name: &str| {
        if is_identifier(name) && !out.iter().any(|existing| existing == name) {
            out.push(name.to_string());
        }
    };
    match command {
        Command::Simple(simple) => {
            // Skip environment prefixes (`IFS=: read ...`).
            let start = simple
                .words
                .iter()
                .position(|word| {
                    word.split_once('=')
                        .is_none_or(|(name, _)| !is_identifier(name.trim_end_matches('+')))
                })
                .unwrap_or(0);
            let words = if in_list {
                &simple.words[..]
            } else {
                &simple.words[start..]
            };
            let Some(first) = words.first() else {
                return;
            };
            let args = &words[1..];
            match first.as_str() {
                "read" => {
                    let mut skip_next = false;
                    for word in args {
                        if skip_next {
                            skip_next = false;
                            continue;
                        }
                        if word.starts_with('-') {
                            // Options taking a value; `-a name` names the target.
                            skip_next = matches!(
                                word.as_str(),
                                "-p" | "-d" | "-n" | "-N" | "-t" | "-u" | "-i"
                            );
                            continue;
                        }
                        push(word);
                    }
                }
                "mapfile" | "readarray" => {
                    // The array is the first argument that is not an option
                    // (or an option value) or a redirection.
                    let mut skip_next = false;
                    for word in args {
                        if skip_next {
                            skip_next = false;
                            continue;
                        }
                        if word.starts_with('-') {
                            skip_next = matches!(
                                word.as_str(),
                                "-d" | "-n" | "-O" | "-s" | "-u" | "-C" | "-c"
                            );
                            continue;
                        }
                        if word.starts_with(['<', '>']) {
                            break;
                        }
                        push(word);
                        break;
                    }
                }
                "printf" => {
                    if let [flag, name, ..] = args
                        && flag == "-v"
                    {
                        push(name.trim_matches(|c| c == '"' || c == '\''));
                    }
                }
                "local" | "declare" | "typeset" if in_list => {
                    for word in args.iter().filter(|word| !word.starts_with('-')) {
                        push(word.split_once('=').map(|(name, _)| name).unwrap_or(word));
                    }
                }
                _ if in_list => {
                    for word in &simple.words {
                        let Some((name, _)) = word.split_once('=') else {
                            break;
                        };
                        push(name.trim_end_matches('+'));
                    }
                }
                _ => {}
            }
        }
        Command::Connection(connection) => {
            let in_list = connection.op != Connector::Pipe;
            collect_shell_assigned(&connection.left, in_list, out);
            if connection.op != Connector::Pipe {
                collect_shell_assigned(&connection.right, in_list, out);
            }
        }
        Command::Redirect(inner, _) => collect_shell_assigned(inner, in_list, out),
        _ => {}
    }
}
