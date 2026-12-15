//! Structural view of a single Bash word.
//!
//! A Bash word is a concatenation of unquoted text, single-quoted text,
//! double-quoted text and parameter expansions. This module splits a word into
//! literal text and simple variable references so that it can be rendered as an
//! Amber text literal. Anything that cannot be represented faithfully (globs,
//! command substitutions, complex parameter expansions, ...) makes the word
//! unsupported, so callers fall back to a shell command literal.

use super::arithmetic::render_arithmetic_int;
use super::context::{RenderContext, VarType};
use super::syntax::is_identifier;

#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) enum WordPart {
    Literal(String),
    Var {
        alias: String,
        ty: VarType,
        /// Quoted, or a value that word splitting cannot change.
        quoted: bool,
    },
    /// An arithmetic expansion rendered as an Amber `Int` expression.
    Expr(String),
}

/// Splits a Bash word into literal text and resolved variable references.
/// Returns `None` when the word contains anything that is not plain text or a
/// variable known to Amber.
pub(crate) fn parse_word_parts(word: &str, ctx: &RenderContext) -> Option<Vec<WordPart>> {
    let chars: Vec<char> = word.chars().collect();
    let mut parts = Vec::new();
    let mut literal = String::new();
    let mut i = 0usize;
    let mut in_double = false;

    let flush = |literal: &mut String, parts: &mut Vec<WordPart>| {
        if !literal.is_empty() {
            parts.push(WordPart::Literal(std::mem::take(literal)));
        }
    };

    while i < chars.len() {
        let ch = chars[i];

        if in_double {
            match ch {
                '"' => {
                    in_double = false;
                    i += 1;
                }
                '\\' => {
                    let next = chars.get(i + 1).copied()?;
                    if matches!(next, '$' | '`' | '"' | '\\') {
                        literal.push(next);
                        i += 2;
                    } else if next == '\n' {
                        i += 2;
                    } else {
                        literal.push('\\');
                        i += 1;
                    }
                }
                '`' => return None,
                '$' => {
                    let (part, next) = parse_dollar(&chars, i, ctx, true)?;
                    match part {
                        Some(part) => {
                            flush(&mut literal, &mut parts);
                            parts.push(part);
                        }
                        None => literal.push('$'),
                    }
                    i = next;
                }
                _ => {
                    literal.push(ch);
                    i += 1;
                }
            }
            continue;
        }

        match ch {
            '"' => {
                in_double = true;
                i += 1;
            }
            '\'' => {
                let close = chars[i + 1..].iter().position(|c| *c == '\'')? + i + 1;
                literal.extend(&chars[i + 1..close]);
                i = close + 1;
            }
            '\\' => {
                let next = chars.get(i + 1).copied()?;
                if next != '\n' {
                    literal.push(next);
                }
                i += 2;
            }
            '$' => {
                // `$'...'` and `$"..."` have special meaning in Bash.
                if matches!(chars.get(i + 1), Some('\'' | '"')) {
                    return None;
                }
                let (part, next) = parse_dollar(&chars, i, ctx, false)?;
                match part {
                    Some(part) => {
                        flush(&mut literal, &mut parts);
                        parts.push(part);
                    }
                    None => literal.push('$'),
                }
                i = next;
            }
            // Globs, brace expansion, tilde expansion, command substitution and
            // redirections are not plain text.
            '*' | '?' | '[' | '{' | '`' | '<' | '>' | '(' | ')' | '|' | '&' | ';' => return None,
            // `~` expands at the start of a word and after `=` or `:`.
            '~' if i == 0 || matches!(chars[i - 1], '=' | ':') => return None,
            '=' if i == 0 => {
                literal.push(ch);
                i += 1;
            }
            _ => {
                literal.push(ch);
                i += 1;
            }
        }
    }

    if in_double {
        return None;
    }

    flush(&mut literal, &mut parts);
    Some(parts)
}

/// Parses a `$...` expansion starting at `start`. Returns the parsed part
/// (`None` for a literal dollar sign) and the index right after it.
fn parse_dollar(
    chars: &[char],
    start: usize,
    ctx: &RenderContext,
    quoted: bool,
) -> Option<(Option<WordPart>, usize)> {
    let Some(&next) = chars.get(start + 1) else {
        return Some((None, start + 1));
    };

    if next == '?' {
        return Some((
            Some(WordPart::Expr(ctx.status_expr().to_string())),
            start + 2,
        ));
    }

    if next == '{' {
        let close = chars[start + 2..].iter().position(|c| *c == '}')? + start + 2;
        let name: String = chars[start + 2..close].iter().collect();
        if name == "?" {
            return Some((
                Some(WordPart::Expr(ctx.status_expr().to_string())),
                close + 1,
            ));
        }
        // `${#name}` and `${#name[@]}`: length of a text or an array.
        if let Some(target) = name.strip_prefix('#')
            && !target.is_empty()
        {
            let target = target
                .strip_suffix("[@]")
                .or_else(|| target.strip_suffix("[*]"))
                .unwrap_or(target);
            if !is_identifier(target) {
                return None;
            }
            let alias = ctx.resolve_var(target)?;
            let ty = ctx.alias_type(&alias);
            let wants_array = target.len() + 1 < name.len();
            if ty == VarType::Int || ty.is_array() != wants_array {
                return None;
            }
            return Some((Some(WordPart::Expr(format!("len({alias})"))), close + 1));
        }
        let part = resolve_name(&name, ctx, quoted)?;
        return Some((Some(part), close + 1));
    }

    if next.is_ascii_alphabetic() || next == '_' {
        let mut end = start + 2;
        while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_') {
            end += 1;
        }
        let name: String = chars[start + 1..end].iter().collect();
        let part = resolve_name(&name, ctx, quoted)?;
        return Some((Some(part), end));
    }

    if next.is_ascii_digit() {
        let name = next.to_string();
        let part = resolve_name(&name, ctx, quoted)?;
        return Some((Some(part), start + 2));
    }

    if next == '(' && chars.get(start + 2) == Some(&'(') {
        let close = find_arithmetic_end(chars, start + 3)?;
        let inner: String = chars[start + 3..close].iter().collect();
        let code = render_arithmetic_int(&inner, ctx)?;
        return Some((Some(WordPart::Expr(code)), close + 2));
    }

    // Special parameters (`$@`, `$#`, `$?`, ...) and `$(` are not plain text.
    if matches!(next, '@' | '*' | '#' | '$' | '!' | '-' | '(') {
        return None;
    }

    Some((None, start + 1))
}

/// Finds the `))` closing an arithmetic expansion whose body starts at `from`.
fn find_arithmetic_end(chars: &[char], from: usize) -> Option<usize> {
    let mut depth = 0usize;
    let mut i = from;
    while i + 1 < chars.len() {
        match chars[i] {
            '(' => depth += 1,
            ')' if depth > 0 => depth -= 1,
            ')' if chars[i + 1] == ')' => return Some(i),
            ')' => return None,
            _ => {}
        }
        i += 1;
    }
    None
}

fn resolve_name(name: &str, ctx: &RenderContext, quoted: bool) -> Option<WordPart> {
    let alias = if let Ok(index) = name.parse::<usize>() {
        if index == 0 {
            return None;
        }
        ctx.resolve_positional(index)?
    } else if is_identifier(name) {
        ctx.resolve_var(name)?
    } else {
        return None;
    };
    let ty = ctx.alias_type(&alias);
    if ty.is_array() {
        return None;
    }
    let quoted = quoted || ctx.is_split_safe(&alias);
    Some(WordPart::Var { alias, ty, quoted })
}

/// Returns true when an unquoted expansion of a text variable appears in the
/// parts. Such expansions are subject to word splitting and globbing in Bash.
pub(crate) fn has_unquoted_text_expansion(parts: &[WordPart]) -> bool {
    parts.iter().any(|part| {
        matches!(
            part,
            WordPart::Var {
                quoted: false,
                ty: VarType::Text,
                ..
            }
        )
    })
}

/// Escapes plain text so it can be placed inside an Amber text literal.
pub(crate) fn escape_amber_text(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for ch in text.chars() {
        match ch {
            '\\' => out.push_str("\\\\"),
            '"' => out.push_str("\\\""),
            '{' => out.push_str("\\{"),
            _ => out.push(ch),
        }
    }
    out
}

/// Renders the parts as the contents of an Amber text literal (without quotes).
pub(crate) fn parts_to_text_content(parts: &[WordPart]) -> String {
    let mut out = String::new();
    for part in parts {
        match part {
            WordPart::Literal(text) => out.push_str(&escape_amber_text(text)),
            WordPart::Var { alias, .. } => {
                out.push('{');
                out.push_str(alias);
                out.push('}');
            }
            WordPart::Expr(code) => {
                out.push('{');
                out.push_str(code);
                out.push('}');
            }
        }
    }
    out
}

/// Returns the literal value of a word when it contains no expansions at all.
pub(crate) fn word_literal_value(word: &str, ctx: &RenderContext) -> Option<String> {
    let mut out = String::new();
    for part in parse_word_parts(word, ctx)? {
        match part {
            WordPart::Literal(text) => out.push_str(&text),
            WordPart::Var { .. } | WordPart::Expr(_) => return None,
        }
    }
    Some(out)
}

/// Returns true when the word contains an unquoted redirection operator.
pub(crate) fn has_unquoted_redirection(word: &str) -> bool {
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;
    let mut depth = 0usize;
    let chars: Vec<char> = word.chars().collect();

    for (index, ch) in chars.iter().copied().enumerate() {
        if escaped {
            escaped = false;
            continue;
        }
        if ch == '\\' && !in_single {
            escaped = true;
            continue;
        }
        if ch == '\'' && !in_double {
            in_single = !in_single;
            continue;
        }
        if ch == '"' && !in_single {
            in_double = !in_double;
            continue;
        }
        if in_single || in_double {
            continue;
        }
        if ch == '(' && index > 0 && chars[index - 1] == '$' {
            depth += 1;
            continue;
        }
        if ch == '(' && depth > 0 {
            depth += 1;
            continue;
        }
        if ch == ')' && depth > 0 {
            depth -= 1;
            continue;
        }
        if depth == 0 && (ch == '<' || ch == '>') {
            return true;
        }
    }

    false
}
