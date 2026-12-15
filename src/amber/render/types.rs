//! Flow-insensitive type inference for Bash variables.
//!
//! Every Bash variable holds text, but Amber is statically typed. Before
//! rendering, all native assignments of each variable name are collected and
//! joined into a single Amber type. Integer-only variables become `Int`, arrays
//! become `[Int]` / `[Text]`, everything else becomes `Text`. Variables that are
//! used both as arrays and as scalars cannot be represented and stay in Bash
//! (they are only ever touched through shell command literals).

use std::collections::{HashMap, HashSet};

use crate::bash::ast::*;

use super::analysis::referenced_names;
use super::context::VarType;
use super::syntax::{is_identifier, is_int_literal, strip_outer_double_quotes};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum Inferred {
    Known(VarType),
    Conflict,
}

#[derive(Debug, Clone, Default)]
pub(crate) struct TypeInfo {
    vars: HashMap<String, Inferred>,
    /// Variables whose value never contains whitespace or glob characters, so
    /// an unquoted expansion behaves like a quoted one.
    split_safe: HashSet<String>,
    params: HashMap<(String, usize), VarType>,
    returns: HashMap<String, VarType>,
    /// Variables that may hold an `echo` option such as `-n` or `-e`.
    echo_options: HashSet<String>,
    /// `local` variables that functions called by the declaring function use.
    dynamically_scoped: HashSet<String>,
    /// Variables declared as associative arrays.
    associative: HashSet<String>,
}

impl TypeInfo {
    pub(crate) fn is_associative(&self, raw: &str) -> bool {
        self.associative.contains(raw)
    }

    pub(crate) fn set_dynamically_scoped(&mut self, names: HashSet<String>) {
        self.dynamically_scoped = names;
    }

    pub(crate) fn is_dynamically_scoped(&self, raw: &str) -> bool {
        self.dynamically_scoped.contains(raw)
    }

    pub(crate) fn may_be_echo_option(&self, raw: &str) -> bool {
        self.echo_options.contains(raw)
    }

    pub(crate) fn var(&self, raw: &str) -> Option<Inferred> {
        self.vars.get(raw).copied()
    }

    pub(crate) fn is_split_safe(&self, raw: &str) -> bool {
        self.split_safe.contains(raw)
    }

    pub(crate) fn param(&self, function: &str, index: usize) -> VarType {
        self.params
            .get(&(function.to_string(), index))
            .copied()
            .unwrap_or(VarType::Text)
    }

    pub(crate) fn function_return(&self, function: &str) -> Option<VarType> {
        self.returns.get(function).copied()
    }
}

#[derive(Debug, Clone)]
enum Source {
    Int,
    Text { split_safe: bool },
    Array { all_int: bool },
    Ref(String),
    Positional { function: String, index: usize },
    ElementOf(String),
    Call(String),
    Conflict,
}

#[derive(Debug, Default)]
struct Facts {
    assignments: Vec<(String, Source)>,
    calls: Vec<(String, Vec<Source>)>,
    returns: Vec<(String, Source)>,
    echo_options: Vec<String>,
    associative: Vec<String>,
}

/// Information about function shapes that the inference needs.
pub(crate) trait FunctionShapes {
    /// Returns the words echoed in tail position when the function returns its
    /// output through `echo` only.
    fn echo_return_words(&self, function: &FunctionDef) -> Option<Vec<String>>;
}

pub(crate) fn infer_types(program: &Program, shapes: &dyn FunctionShapes) -> TypeInfo {
    let mut functions = HashSet::new();
    collect_function_names(&program.statements, &mut functions);

    let mut facts = Facts::default();
    let mut collector = Collector {
        facts: &mut facts,
        functions: &functions,
        current_function: None,
        shapes,
    };
    collector.commands(&program.statements);

    // Variables referenced by name at run time (`${!name}`, `eval`,
    // `declare -n`) must keep their Bash names: keep every variable in Bash.
    if uses_dynamic_variable_names(&program.statements) {
        let names: Vec<String> = facts
            .assignments
            .iter()
            .map(|(name, _)| name.clone())
            .collect();
        for name in names {
            facts.assignments.push((name, Source::Conflict));
        }
    }

    // Amber variables always hold a value; a variable whose unset state is
    // tested (`${x-default}`, `${x+set}`, `[[ -v x ]]`) stays in Bash.
    let (unset_tested, empty_tested) = set_tested_names(&program.statements);
    for name in unset_tested {
        facts.assignments.push((name, Source::Conflict));
    }
    // `${x:-default}` sees an unassigned variable as empty: such variables
    // are text (an Amber `Int` starts as 0).
    for name in empty_tested {
        facts
            .assignments
            .push((name, Source::Text { split_safe: false }));
    }

    solve(&facts)
}

fn set_tested_names(commands: &[Command]) -> (HashSet<String>, HashSet<String>) {
    let mut names = HashSet::new();
    let mut empty_tested = HashSet::new();
    for command in commands {
        command.walk(&mut |inner| {
            let words = inner.own_words();
            let is_test = matches!(inner, Command::Simple(simple)
                if simple.words.first().is_some_and(|w| matches!(w.as_str(), "[[" | "[" | "test")));
            for (index, word) in words.iter().enumerate() {
                if is_test
                    && *word == "-v"
                    && let Some(next) = words.get(index + 1)
                {
                    let name = next.trim_matches(|c| c == '"' || c == '\'');
                    if is_identifier(name) {
                        names.insert(name.to_string());
                    }
                }
                let mut rest = *word;
                while let Some(start) = rest.find("${") {
                    let after = &rest[start + 2..];
                    let end = after
                        .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
                        .unwrap_or(after.len());
                    let name = &after[..end];
                    if is_identifier(name) {
                        let op = &after[end..];
                        // `${x:?msg}` also prints the variable name.
                        if op.starts_with(['-', '+', '=', '?']) || op.starts_with(":?") {
                            names.insert(name.to_string());
                        } else if op.starts_with(":-")
                            || op.starts_with(":+")
                            || op.starts_with(":=")
                        {
                            empty_tested.insert(name.to_string());
                        }
                    }
                    rest = after;
                }
            }
        });
    }
    (names, empty_tested)
}

/// Shell variables with a special meaning (or that are usually exported):
/// they must keep their name.
pub(crate) fn is_special_shell_variable(name: &str) -> bool {
    matches!(
        name,
        "IFS"
            | "PATH"
            | "HOME"
            | "PWD"
            | "OLDPWD"
            | "SHELL"
            | "USER"
            | "LOGNAME"
            | "LANG"
            | "LANGUAGE"
            | "TERM"
            | "TZ"
            | "TMPDIR"
            | "EDITOR"
            | "VISUAL"
            | "PAGER"
            | "PS1"
            | "PS2"
            | "PS3"
            | "PS4"
            | "OPTARG"
            | "OPTIND"
            | "OPTERR"
            | "REPLY"
            | "RANDOM"
            | "SECONDS"
            | "LINENO"
            | "FUNCNAME"
            | "PIPESTATUS"
            | "HOSTNAME"
            | "UID"
            | "EUID"
            | "PPID"
            | "SHLVL"
            | "HISTFILE"
            | "HISTSIZE"
            | "CDPATH"
            | "GLOBIGNORE"
            | "COLUMNS"
            | "LINES"
            | "MAIL"
            | "TIMEFORMAT"
            | "POSIXLY_CORRECT"
    ) || name.starts_with("BASH")
        || name.starts_with("LC_")
}

fn uses_dynamic_variable_names(commands: &[Command]) -> bool {
    let mut found = false;
    for command in commands {
        command.walk(&mut |inner| {
            if let Command::Simple(simple) = inner {
                let first = simple.words.first().map(String::as_str);
                // `printf -v "$1"` assigns a variable named at run time.
                let printf_to_dynamic = first == Some("printf")
                    && matches!(simple.words.get(1).map(String::as_str), Some("-v"))
                    && simple.words.get(2).is_some_and(|name| name.contains('$'));
                if printf_to_dynamic
                    || matches!(first, Some("eval"))
                    || (matches!(first, Some("declare" | "local" | "typeset"))
                        && simple
                            .words
                            .iter()
                            // `-n` name references; `-i` evaluates assigned
                            // values as arithmetic that may name variables.
                            .any(|word| word.starts_with('-') && word.contains(['n', 'i'])))
                {
                    found = true;
                }
            }
            for word in inner.own_words() {
                if has_indirect_expansion(word) {
                    found = true;
                }
            }
        });
    }
    found
}

/// `${!name}` (but not `${!name[@]}`, the list of array keys).
fn has_indirect_expansion(word: &str) -> bool {
    let mut rest = word;
    while let Some(start) = rest.find("${!") {
        let after = &rest[start + 3..];
        let name_end = after
            .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
            .unwrap_or(after.len());
        if name_end > 0 && !after[name_end..].starts_with('[') {
            return true;
        }
        rest = after;
    }
    false
}

fn collect_function_names(commands: &[Command], out: &mut HashSet<String>) {
    for command in commands {
        command.walk(&mut |inner| {
            if let Command::Function(function) = inner {
                out.insert(function.name.clone());
            }
        });
    }
}

struct Collector<'a> {
    facts: &'a mut Facts,
    functions: &'a HashSet<String>,
    current_function: Option<String>,
    shapes: &'a dyn FunctionShapes,
}

impl Collector<'_> {
    fn commands(&mut self, commands: &[Command]) {
        for command in commands {
            self.command(command);
        }
    }

    fn command(&mut self, command: &Command) {
        match command {
            Command::Simple(simple) => self.simple(simple),
            Command::Arithmetic(arith) => {
                if let Some(name) = arithmetic_assignment_target(&arith.expression) {
                    self.facts.assignments.push((name, Source::Int));
                }
            }
            Command::Background(inner) | Command::Redirect(inner, _) | Command::Not(inner) => {
                self.command(inner)
            }
            Command::Connection(connection) => {
                self.command(&connection.left);
                self.command(&connection.right);
            }
            Command::If(if_cmd) => {
                self.command(&if_cmd.condition);
                self.commands(&if_cmd.then_body);
                if let Some(body) = &if_cmd.else_body {
                    self.commands(body);
                }
            }
            Command::While(while_cmd) => {
                self.command(&while_cmd.condition);
                self.commands(&while_cmd.body);
            }
            Command::For(for_cmd) => {
                let source = self.for_items_source(&for_cmd.items);
                self.facts
                    .assignments
                    .push((for_cmd.variable.clone(), source));
                self.commands(&for_cmd.body);
            }
            Command::CStyleFor(for_cmd) => {
                for segment in [&for_cmd.init, &for_cmd.update] {
                    for part in segment.split(',') {
                        if let Some(name) = arithmetic_assignment_target(part) {
                            self.facts.assignments.push((name, Source::Int));
                        }
                    }
                }
                self.commands(&for_cmd.body);
            }
            Command::Case(case_cmd) => {
                for clause in &case_cmd.clauses {
                    self.commands(&clause.body);
                }
            }
            Command::Function(function) => {
                let previous = self.current_function.replace(function.name.clone());
                if let Some(words) = self.shapes.echo_return_words(function) {
                    for word in words {
                        let source = self.word_source(&word);
                        self.facts.returns.push((function.name.clone(), source));
                    }
                }
                self.commands(&function.body);
                self.current_function = previous;
            }
            Command::Group(body) | Command::Subshell(body) => self.commands(body),
        }
    }

    fn simple(&mut self, simple: &SimpleCommand) {
        let Some(first) = simple.words.first() else {
            return;
        };

        // A trap handler runs later as shell code and sees variables under
        // their Bash names.
        if first == "trap" {
            for name in referenced_names(&[Command::Simple(simple.clone())]) {
                self.facts.assignments.push((name, Source::Conflict));
            }
            return;
        }

        if self.functions.contains(first) {
            let args = simple.words[1..]
                .iter()
                .map(|word| self.word_source(word))
                .collect();
            self.facts.calls.push((first.clone(), args));
            return;
        }

        if first == "let" {
            for word in &simple.words[1..] {
                let expression = word.trim_matches(|c| c == '"' || c == '\'');
                if let Some(name) = arithmetic_assignment_target(expression) {
                    self.facts.assignments.push((name, Source::Int));
                }
            }
            return;
        }

        // Commands that store arbitrary text into variables named by arguments.
        if matches!(first.as_str(), "read" | "mapfile" | "readarray" | "printf") {
            // `read -a`, `mapfile` and `readarray` fill arrays.
            let fills_array = first != "printf"
                && (first != "read"
                    || simple.words[1..]
                        .iter()
                        .any(|word| word.starts_with('-') && word.contains('a')));
            for (index, word) in simple.words.iter().enumerate().skip(1) {
                // `printf -v name format args`: only `name` is assigned.
                if first == "printf" && simple.words[index - 1] != "-v" {
                    continue;
                }
                if is_identifier(word) {
                    let source = if is_special_shell_variable(word) {
                        Source::Conflict
                    } else if fills_array {
                        Source::Array { all_int: false }
                    } else {
                        Source::Text { split_safe: false }
                    };
                    self.facts.assignments.push((word.clone(), source));
                }
            }
            return;
        }

        let (is_declaration, start) = match first.as_str() {
            "local" | "declare" | "typeset" | "readonly" | "export" => (true, 1usize),
            _ => (false, 0usize),
        };
        // Exported variables are seen by other programs under their Bash name,
        // so they have to stay shell variables.
        // Read-only variables cannot be redeclared by Amber either.
        let exported = first == "export"
            || first == "readonly"
            || (is_declaration
                && simple.words[1..]
                    .iter()
                    .any(|word| word.starts_with('-') && word.contains('x')));

        let flags: String = if is_declaration {
            simple.words[1..]
                .iter()
                .filter_map(|word| word.strip_prefix('-'))
                .collect()
        } else {
            String::new()
        };
        // Associative arrays have no Amber equivalent.
        if flags.contains('A') {
            for word in &simple.words[1..] {
                let name = word.split_once('=').map(|(name, _)| name).unwrap_or(word);
                if is_identifier(name) {
                    self.facts.associative.push(name.to_string());
                }
            }
        }
        // Attributes that change how Bash stores values (associative,
        // read-only, upper/lower/capitalized case) keep the variable in Bash.
        let associative = flags.contains(['A', 'r', 'u', 'l', 'c']);

        let assignment_words = simple.words[start..]
            .iter()
            .filter(|word| !(is_declaration && word.starts_with('-')));
        // `x=1 cmd` only sets `x` in the environment of `cmd`.
        let is_env_prefix = !is_declaration
            && simple.words.iter().any(|word| {
                word.split_once('=')
                    .is_none_or(|(name, _)| !is_identifier(name.trim_end_matches('+')))
            });

        for word in assignment_words {
            // `arr[i]=value` assigns an element.
            if let Some((target, value)) = word.split_once('=')
                && let Some((name, _)) = target.split_once('[')
                && target.ends_with(']')
                && is_identifier(name)
            {
                let source = if exported || associative || is_special_shell_variable(name) {
                    Source::Conflict
                } else {
                    Source::Array {
                        all_int: is_int_literal(value),
                    }
                };
                self.facts.assignments.push((name.to_string(), source));
                if !is_declaration {
                    break;
                }
                continue;
            }
            let (name, value, append) = match word.split_once('=') {
                Some((name, value)) => match name.strip_suffix('+') {
                    Some(name) => (name, Some(value), true),
                    None => (name, Some(value), false),
                },
                None => (word.as_str(), None, false),
            };
            if !is_identifier(name) {
                if is_declaration {
                    continue;
                }
                break;
            }

            let source = if exported || associative || is_special_shell_variable(name) {
                Source::Conflict
            } else if is_env_prefix {
                break;
            } else {
                match value {
                    // `local -a x` declares an empty array.
                    None if flags.contains('a') => Source::Array { all_int: true },
                    // `local x` declares an empty text variable.
                    None => Source::Text { split_safe: false },
                    Some(value) if value.trim_start().starts_with('(') => array_source(value),
                    Some(_) if append => Source::Text { split_safe: false },
                    Some(value) => {
                        if is_echo_option_literal(value) {
                            self.facts.echo_options.push(name.to_string());
                        }
                        self.value_source(value)
                    }
                }
            };
            self.facts.assignments.push((name.to_string(), source));
        }

        // Command substitutions calling functions also pass arguments.
        for word in &simple.words {
            for (name, args) in command_substitution_calls(word, self.functions) {
                let args = args.iter().map(|arg| self.word_source(arg)).collect();
                self.facts.calls.push((name, args));
            }
        }
    }

    fn for_items_source(&self, items: &[String]) -> Source {
        if items.len() == 1 {
            let raw = strip_outer_double_quotes(&items[0]);
            if let Some(inner) = raw.strip_prefix("${").and_then(|s| s.strip_suffix('}'))
                && let Some(name) = inner
                    .strip_suffix("[@]")
                    .or_else(|| inner.strip_suffix("[*]"))
                && is_identifier(name)
            {
                return Source::ElementOf(name.to_string());
            }
        }
        if !items.is_empty() && items.iter().all(|item| is_int_literal(item)) {
            return Source::Int;
        }
        Source::Text { split_safe: false }
    }

    fn value_source(&self, value: &str) -> Source {
        let value = value.trim();
        if is_int_literal(value) {
            return Source::Int;
        }
        if value.starts_with("$((") && value.ends_with("))") {
            return Source::Int;
        }
        if let Some(inner) = value.strip_prefix("$(").and_then(|s| s.strip_suffix(')'))
            && let Some(name) = inner.split_whitespace().next()
            && self.functions.contains(name)
        {
            return Source::Call(name.to_string());
        }
        self.word_source(value)
    }

    fn word_source(&self, word: &str) -> Source {
        if is_int_literal(word) {
            return Source::Int;
        }
        if is_split_safe_literal(word) {
            return Source::Text { split_safe: true };
        }
        if word.starts_with("$((") && word.ends_with("))") {
            return Source::Int;
        }
        let raw = strip_outer_double_quotes(word);
        if raw == "$?" || raw == "${?}" {
            return Source::Int;
        }
        let name = raw
            .strip_prefix("${")
            .and_then(|s| s.strip_suffix('}'))
            .or_else(|| raw.strip_prefix('$'));
        if let Some(name) = name {
            if is_identifier(name) {
                return Source::Ref(name.to_string());
            }
            if let Ok(index) = name.parse::<usize>()
                && index > 0
                && let Some(function) = &self.current_function
            {
                return Source::Positional {
                    function: function.clone(),
                    index,
                };
            }
        }
        Source::Text { split_safe: false }
    }
}

/// A literal value that `echo` would take as an option (`-n`, `-e`, `-neE`).
fn is_echo_option_literal(value: &str) -> bool {
    let unquoted: String = value.chars().filter(|c| !matches!(c, '"' | '\'')).collect();
    unquoted.strip_prefix('-').is_some_and(|flags| {
        !flags.is_empty() && flags.chars().all(|c| matches!(c, 'n' | 'e' | 'E'))
    })
}

/// A literal word whose value has no whitespace or glob characters.
fn is_split_safe_literal(word: &str) -> bool {
    // An empty value disappears entirely when unquoted.
    word.chars().any(|c| !matches!(c, '"' | '\''))
        && !word.contains(['$', '`', '\\'])
        && !word
            .chars()
            .filter(|c| !matches!(c, '"' | '\''))
            .any(|c| c.is_whitespace() || matches!(c, '*' | '?' | '['))
}

fn array_source(value: &str) -> Source {
    let trimmed = value.trim();
    let Some(inner) = trimmed.strip_prefix('(').and_then(|s| s.strip_suffix(')')) else {
        return Source::Conflict;
    };
    let items: Vec<&str> = inner.split_whitespace().collect();
    Source::Array {
        all_int: !items.is_empty() && items.iter().all(|item| is_int_literal(item)),
    }
}

/// Returns the variable assigned by an arithmetic statement such as `x = 1`,
/// `x += 2`, `x++` or `--x`.
pub(crate) fn arithmetic_assignment_target(expression: &str) -> Option<String> {
    let compact: String = expression.chars().filter(|c| !c.is_whitespace()).collect();
    for suffix in ["++", "--"] {
        if let Some(name) = compact.strip_suffix(suffix)
            && is_identifier(name)
        {
            return Some(name.to_string());
        }
        if let Some(name) = compact.strip_prefix(suffix)
            && is_identifier(name)
        {
            return Some(name.to_string());
        }
    }

    let end = compact
        .char_indices()
        .find(|(_, c)| !(c.is_ascii_alphanumeric() || *c == '_'))
        .map(|(index, _)| index)?;
    let name = &compact[..end];
    if !is_identifier(name) {
        return None;
    }
    let rest = &compact[end..];
    let is_assignment = [
        "=", "+=", "-=", "*=", "/=", "%=", "|=", "&=", "^=", "<<=", ">>=",
    ]
    .iter()
    .any(|op| rest.starts_with(op))
        && !rest.starts_with("==");
    is_assignment.then(|| name.to_string())
}

/// Finds `$(name args...)` command substitutions that call a known function.
fn command_substitution_calls(
    word: &str,
    functions: &HashSet<String>,
) -> Vec<(String, Vec<String>)> {
    let mut calls = Vec::new();
    let mut rest = word;
    while let Some(start) = rest.find("$(") {
        let after = &rest[start + 2..];
        if let Some(arithmetic) = after.strip_prefix('(') {
            rest = arithmetic;
            continue;
        }
        let Some(end) = after.find(')') else {
            break;
        };
        let inner = &after[..end];
        let mut words = inner.split_whitespace().map(ToOwned::to_owned);
        if let Some(name) = words.next()
            && functions.contains(&name)
        {
            calls.push((name, words.collect()));
        }
        rest = &after[end..];
    }
    calls
}

fn join(current: Option<Inferred>, next: Option<VarType>) -> Option<Inferred> {
    let Some(next) = next else {
        return current;
    };
    let Some(current) = current else {
        return Some(Inferred::Known(next));
    };
    let Inferred::Known(current) = current else {
        return Some(Inferred::Conflict);
    };
    let joined = match (current, next) {
        (a, b) if a == b => Inferred::Known(a),
        (VarType::Int, VarType::Text) | (VarType::Text, VarType::Int) => {
            Inferred::Known(VarType::Text)
        }
        (VarType::IntArray, VarType::TextArray) | (VarType::TextArray, VarType::IntArray) => {
            Inferred::Known(VarType::TextArray)
        }
        _ => Inferred::Conflict,
    };
    Some(joined)
}

fn solve(facts: &Facts) -> TypeInfo {
    let assigned: HashSet<&str> = facts
        .assignments
        .iter()
        .map(|(name, _)| name.as_str())
        .collect();
    let mut info = TypeInfo::default();

    // The lattice is tiny (unknown < int < text < conflict), so the fixpoint
    // converges in a handful of iterations.
    for _ in 0..32 {
        let mut vars: HashMap<String, Inferred> = HashMap::new();
        let mut params: HashMap<(String, usize), Inferred> = HashMap::new();
        let mut returns: HashMap<String, Inferred> = HashMap::new();

        for (name, source) in &facts.assignments {
            let resolved = resolve(source, &info, &assigned);
            let entry = match resolved {
                Resolved::Type(ty) => join(vars.get(name).copied(), Some(ty)),
                Resolved::Unknown => vars.get(name).copied(),
                Resolved::Conflict => Some(Inferred::Conflict),
            };
            if let Some(entry) = entry {
                vars.insert(name.clone(), entry);
            }
        }

        for (function, args) in &facts.calls {
            for (index, source) in args.iter().enumerate() {
                let key = (function.clone(), index + 1);
                let resolved = match resolve(source, &info, &assigned) {
                    Resolved::Type(ty) if !ty.is_array() => Some(ty),
                    Resolved::Unknown => None,
                    _ => Some(VarType::Text),
                };
                if let Some(entry) = join(params.get(&key).copied(), resolved) {
                    params.insert(key, entry);
                }
            }
        }

        for (function, source) in &facts.returns {
            let resolved = match resolve(source, &info, &assigned) {
                Resolved::Type(ty) if !ty.is_array() => Some(ty),
                Resolved::Unknown => None,
                _ => Some(VarType::Text),
            };
            if let Some(entry) = join(returns.get(function).copied(), resolved) {
                returns.insert(function.clone(), entry);
            }
        }

        let next = TypeInfo {
            split_safe: HashSet::new(),
            echo_options: HashSet::new(),
            dynamically_scoped: HashSet::new(),
            associative: HashSet::new(),
            vars,
            params: params
                .into_iter()
                .map(|(key, inferred)| (key, scalar(inferred)))
                .collect(),
            returns: returns
                .into_iter()
                .map(|(key, inferred)| (key, scalar(inferred)))
                .collect(),
        };

        let stable =
            next.vars == info.vars && next.params == info.params && next.returns == info.returns;
        info = next;
        if stable {
            break;
        }
    }

    // Split safety: a variable is safe when all of its sources are safe.
    // Changing `IFS` changes how every unquoted expansion is split.
    let mut split_safe: HashSet<String> = if assigned.contains("IFS") {
        HashSet::new()
    } else {
        assigned.iter().map(|name| name.to_string()).collect()
    };
    loop {
        let before = split_safe.len();
        for (name, source) in &facts.assignments {
            let safe = match source {
                Source::Int => true,
                Source::Text { split_safe } => *split_safe,
                Source::Ref(other) => split_safe.contains(other),
                Source::ElementOf(array) => {
                    matches!(
                        info.vars.get(array),
                        Some(Inferred::Known(VarType::IntArray))
                    )
                }
                _ => false,
            };
            if !safe {
                split_safe.remove(name);
            }
        }
        if split_safe.len() == before {
            break;
        }
    }
    info.split_safe = split_safe;

    let mut echo_options: HashSet<String> = facts.echo_options.iter().cloned().collect();
    loop {
        let before = echo_options.len();
        for (name, source) in &facts.assignments {
            if let Source::Ref(other) = source
                && echo_options.contains(other)
            {
                echo_options.insert(name.clone());
            }
        }
        if echo_options.len() == before {
            break;
        }
    }
    info.echo_options = echo_options;
    info.associative = facts.associative.iter().cloned().collect();

    // Variables whose sources never resolved (e.g. parameters of functions that
    // are never called) hold text like any other Bash variable.
    for name in assigned {
        info.vars
            .entry(name.to_string())
            .or_insert(Inferred::Known(VarType::Text));
    }

    info
}

fn scalar(inferred: Inferred) -> VarType {
    match inferred {
        Inferred::Known(VarType::Int) => VarType::Int,
        _ => VarType::Text,
    }
}

enum Resolved {
    Type(VarType),
    Unknown,
    Conflict,
}

fn resolve(source: &Source, info: &TypeInfo, assigned: &HashSet<&str>) -> Resolved {
    match source {
        Source::Int => Resolved::Type(VarType::Int),
        Source::Text { .. } => Resolved::Type(VarType::Text),
        Source::Array { all_int: true } => Resolved::Type(VarType::IntArray),
        Source::Array { all_int: false } => Resolved::Type(VarType::TextArray),
        Source::Conflict => Resolved::Conflict,
        Source::Ref(name) => match info.vars.get(name) {
            Some(Inferred::Known(ty)) if !ty.is_array() => Resolved::Type(*ty),
            Some(_) => Resolved::Type(VarType::Text),
            None if assigned.contains(name.as_str()) => Resolved::Unknown,
            // Never assigned in the script: an environment variable.
            None => Resolved::Type(VarType::Text),
        },
        Source::ElementOf(name) => match info.vars.get(name) {
            Some(Inferred::Known(VarType::IntArray)) => Resolved::Type(VarType::Int),
            Some(_) => Resolved::Type(VarType::Text),
            None => Resolved::Unknown,
        },
        Source::Positional { function, index } => {
            match info.params.get(&(function.clone(), *index)) {
                Some(ty) => Resolved::Type(*ty),
                None => Resolved::Unknown,
            }
        }
        Source::Call(function) => match info.returns.get(function) {
            Some(ty) => Resolved::Type(*ty),
            None => Resolved::Unknown,
        },
    }
}
