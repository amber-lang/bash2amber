//! Bash commands with a direct Amber builtin equivalent.

use crate::amber::render::context::RenderContext;
use crate::amber::render::word::{arg_to_text, word_to_int};
use crate::bash::ast::SimpleCommand;

pub mod cd;
pub mod cp;
pub mod exit;
pub mod mv;
pub mod rm;
pub mod sleep;
pub mod touch;

/// Builtins used as statements.
pub(crate) fn render_builtin(simple: &SimpleCommand, ctx: &RenderContext) -> Option<String> {
    let name = simple.words.first()?;
    let args = &simple.words[1..];
    match name.as_str() {
        "cd" => cd::render(args, ctx),
        "clear" if args.is_empty() => Some("clear()".to_string()),
        "cp" => cp::render(args, ctx),
        "exit" => exit::render(args, ctx),
        "mv" => mv::render(args, ctx),
        "rm" => rm::render(args, ctx),
        "sleep" => sleep::render(args, ctx),
        "touch" => touch::render(args, ctx),
        _ => None,
    }
}

/// Builtins whose output is captured (`$(pwd)`).
pub(crate) fn render_builtin_expr(simple: &SimpleCommand, _ctx: &RenderContext) -> Option<String> {
    match simple.words.as_slice() {
        [name] if name == "pwd" => Some("pwd()".to_string()),
        _ => None,
    }
}

/// Splits arguments into flags (single-dash letters) and operands. Returns
/// `None` for long options or `--`.
pub(crate) fn split_flags(args: &[String]) -> Option<(Vec<char>, Vec<&String>)> {
    let mut flags = Vec::new();
    let mut operands = Vec::new();
    for arg in args {
        if let Some(letters) = arg.strip_prefix('-')
            && !letters.is_empty()
            && operands.is_empty()
        {
            if letters.starts_with('-') || !letters.chars().all(|c| c.is_ascii_alphabetic()) {
                return None;
            }
            flags.extend(letters.chars());
        } else {
            operands.push(arg);
        }
    }
    Some((flags, operands))
}

pub(crate) fn path_arg(word: &str, ctx: &RenderContext) -> Option<String> {
    arg_to_text(word, ctx)
}

pub(crate) fn int_arg(word: &str, ctx: &RenderContext) -> Option<String> {
    word_to_int(word, ctx)
}
