//! Translation of Bash arithmetic (`$((...))`, `((...))`) to Amber expressions.
//!
//! Bash arithmetic is C-like and only knows integers: comparisons and logical
//! operators produce `0` / `1`. Amber distinguishes `Int` and `Bool`, so the
//! expression is parsed into a small typed tree and converted where needed.
//! Unsupported operators (bit operations, `**`, assignments inside
//! expressions, ...) make the whole expression unsupported.

use super::context::{RenderContext, VarType};
use super::syntax::{is_identifier, is_int_literal};
use super::types::arithmetic_assignment_target;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Ty {
    Int,
    Bool,
}

#[derive(Debug, Clone)]
struct Expr {
    code: String,
    ty: Ty,
    /// Precedence of the outermost operator (higher binds tighter).
    prec: u8,
}

const PREC_TERNARY: u8 = 1;
const PREC_OR: u8 = 2;
const PREC_AND: u8 = 3;
const PREC_EQUALITY: u8 = 4;
const PREC_RELATIONAL: u8 = 5;
const PREC_ADDITIVE: u8 = 6;
const PREC_MULTIPLICATIVE: u8 = 7;
const PREC_UNARY: u8 = 8;
const PREC_ATOM: u8 = 9;

impl Expr {
    fn atom(code: String, ty: Ty) -> Self {
        Self {
            code,
            ty,
            prec: PREC_ATOM,
        }
    }

    fn wrapped(&self, min_prec: u8) -> String {
        if self.prec < min_prec {
            format!("({})", self.code)
        } else {
            self.code.clone()
        }
    }

    fn into_int(self) -> Expr {
        match self.ty {
            Ty::Int => self,
            Ty::Bool => Expr {
                code: format!("{} then 1 else 0", self.wrapped(PREC_OR)),
                ty: Ty::Int,
                prec: PREC_TERNARY,
            },
        }
    }

    fn into_bool(self) -> Expr {
        match self.ty {
            Ty::Bool => self,
            Ty::Int => Expr {
                code: format!("{} != 0", self.wrapped(PREC_RELATIONAL)),
                ty: Ty::Bool,
                prec: PREC_EQUALITY,
            },
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
enum Token {
    Number(String),
    Name(String),
    Op(&'static str),
}

fn tokenize(text: &str) -> Option<Vec<Token>> {
    let chars: Vec<char> = text.chars().collect();
    let mut tokens = Vec::new();
    let mut i = 0usize;

    while i < chars.len() {
        let ch = chars[i];
        if ch.is_whitespace() {
            i += 1;
            continue;
        }

        if ch.is_ascii_digit() {
            let mut end = i + 1;
            while end < chars.len() && chars[end].is_ascii_alphanumeric() {
                end += 1;
            }
            let number: String = chars[i..end].iter().collect();
            // Octal, hexadecimal and `base#n` literals are not supported.
            if !is_int_literal(&number) || chars.get(end) == Some(&'#') {
                return None;
            }
            tokens.push(Token::Number(number));
            i = end;
            continue;
        }

        if ch.is_ascii_alphabetic() || ch == '_' {
            let mut end = i + 1;
            while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_') {
                end += 1;
            }
            tokens.push(Token::Name(chars[i..end].iter().collect()));
            i = end;
            continue;
        }

        if ch == '$' {
            let next = *chars.get(i + 1)?;
            if next == '{' {
                let close = chars[i + 2..].iter().position(|c| *c == '}')? + i + 2;
                let name: String = chars[i + 2..close].iter().collect();
                tokens.push(Token::Name(name));
                i = close + 1;
                continue;
            }
            if next.is_ascii_alphabetic() || next == '_' {
                let mut end = i + 2;
                while end < chars.len() && (chars[end].is_ascii_alphanumeric() || chars[end] == '_')
                {
                    end += 1;
                }
                tokens.push(Token::Name(chars[i + 1..end].iter().collect()));
                i = end;
                continue;
            }
            if next.is_ascii_digit() {
                tokens.push(Token::Name(next.to_string()));
                i += 2;
                continue;
            }
            return None;
        }

        let rest: String = chars[i..chars.len().min(i + 3)].iter().collect();
        let op = [
            "<=", ">=", "==", "!=", "&&", "||", "+", "-", "*", "/", "%", "<", ">", "!", "(", ")",
            "?", ":",
        ]
        .into_iter()
        .find(|op| rest.starts_with(op))?;

        // Operators Amber has no equivalent for.
        if ["**", "<<", ">>", "++", "--", "+=", "-=", "*=", "/=", "%="]
            .iter()
            .any(|unsupported| rest.starts_with(unsupported))
        {
            return None;
        }
        tokens.push(Token::Op(op));
        i += op.len();
    }

    Some(tokens)
}

struct Parser<'a> {
    tokens: Vec<Token>,
    pos: usize,
    ctx: &'a RenderContext,
}

impl Parser<'_> {
    fn peek_op(&self) -> Option<&'static str> {
        match self.tokens.get(self.pos) {
            Some(Token::Op(op)) => Some(op),
            _ => None,
        }
    }

    fn eat(&mut self, op: &str) -> bool {
        if self.peek_op() == Some(op) {
            self.pos += 1;
            true
        } else {
            false
        }
    }

    fn ternary(&mut self) -> Option<Expr> {
        let condition = self.or()?;
        if !self.eat("?") {
            return Some(condition);
        }
        let when_true = self.ternary()?.into_int();
        if !self.eat(":") {
            return None;
        }
        let when_false = self.ternary()?.into_int();
        let condition = condition.into_bool();
        Some(Expr {
            code: format!(
                "{} then {} else {}",
                condition.wrapped(PREC_OR),
                when_true.wrapped(PREC_OR),
                when_false.wrapped(PREC_TERNARY)
            ),
            ty: Ty::Int,
            prec: PREC_TERNARY,
        })
    }

    fn or(&mut self) -> Option<Expr> {
        let mut left = self.and()?;
        while self.eat("||") {
            let right = self.and()?.into_bool();
            let left_bool = left.into_bool();
            left = Expr {
                code: format!(
                    "{} or {}",
                    left_bool.wrapped(PREC_OR),
                    right.wrapped(PREC_AND)
                ),
                ty: Ty::Bool,
                prec: PREC_OR,
            };
        }
        Some(left)
    }

    fn and(&mut self) -> Option<Expr> {
        let mut left = self.equality()?;
        while self.eat("&&") {
            let right = self.equality()?.into_bool();
            let left_bool = left.into_bool();
            left = Expr {
                code: format!(
                    "{} and {}",
                    left_bool.wrapped(PREC_AND),
                    right.wrapped(PREC_EQUALITY)
                ),
                ty: Ty::Bool,
                prec: PREC_AND,
            };
        }
        Some(left)
    }

    fn equality(&mut self) -> Option<Expr> {
        let mut left = self.relational()?;
        loop {
            let op = match self.peek_op() {
                Some(op @ ("==" | "!=")) => op,
                _ => return Some(left),
            };
            self.pos += 1;
            let right = self.relational()?.into_int();
            let left_int = left.into_int();
            left = Expr {
                code: format!(
                    "{} {op} {}",
                    left_int.wrapped(PREC_RELATIONAL),
                    right.wrapped(PREC_RELATIONAL)
                ),
                ty: Ty::Bool,
                prec: PREC_EQUALITY,
            };
        }
    }

    fn relational(&mut self) -> Option<Expr> {
        let mut left = self.additive()?;
        loop {
            let op = match self.peek_op() {
                Some(op @ ("<" | "<=" | ">" | ">=")) => op,
                _ => return Some(left),
            };
            self.pos += 1;
            let right = self.additive()?.into_int();
            let left_int = left.into_int();
            left = Expr {
                code: format!(
                    "{} {op} {}",
                    left_int.wrapped(PREC_ADDITIVE),
                    right.wrapped(PREC_ADDITIVE)
                ),
                ty: Ty::Bool,
                prec: PREC_RELATIONAL,
            };
        }
    }

    fn additive(&mut self) -> Option<Expr> {
        let mut left = self.multiplicative()?;
        loop {
            let op = match self.peek_op() {
                Some(op @ ("+" | "-")) => op,
                _ => return Some(left),
            };
            self.pos += 1;
            let right = self.multiplicative()?.into_int();
            let left_int = left.into_int();
            left = Expr {
                code: format!(
                    "{} {op} {}",
                    left_int.wrapped(PREC_ADDITIVE),
                    right.wrapped(PREC_MULTIPLICATIVE)
                ),
                ty: Ty::Int,
                prec: PREC_ADDITIVE,
            };
        }
    }

    fn multiplicative(&mut self) -> Option<Expr> {
        let mut left = self.unary()?;
        loop {
            let op = match self.peek_op() {
                Some(op @ ("*" | "/" | "%")) => op,
                _ => return Some(left),
            };
            self.pos += 1;
            let right = self.unary()?.into_int();
            let left_int = left.into_int();
            left = Expr {
                code: format!(
                    "{} {op} {}",
                    left_int.wrapped(PREC_MULTIPLICATIVE),
                    right.wrapped(PREC_UNARY)
                ),
                ty: Ty::Int,
                prec: PREC_MULTIPLICATIVE,
            };
        }
    }

    fn unary(&mut self) -> Option<Expr> {
        if self.eat("-") {
            let operand = self.unary()?.into_int();
            return Some(Expr {
                code: format!("-{}", operand.wrapped(PREC_UNARY)),
                ty: Ty::Int,
                prec: PREC_UNARY,
            });
        }
        if self.eat("+") {
            return Some(self.unary()?.into_int());
        }
        if self.eat("!") {
            let operand = self.unary()?.into_bool();
            return Some(Expr {
                code: format!("not {}", operand.wrapped(PREC_UNARY)),
                ty: Ty::Bool,
                prec: PREC_UNARY,
            });
        }
        self.primary()
    }

    fn primary(&mut self) -> Option<Expr> {
        let token = self.tokens.get(self.pos)?.clone();
        self.pos += 1;
        match token {
            Token::Number(number) => Some(Expr::atom(number, Ty::Int)),
            Token::Name(name) => {
                let (alias, ty) = resolve_operand(&name, self.ctx)?;
                Some(match ty {
                    VarType::Int => Expr::atom(alias, Ty::Int),
                    // Bash evaluates text variables as arithmetic expressions.
                    _ => Expr::atom(format!("({alias} as Int)"), Ty::Int),
                })
            }
            Token::Op("(") => {
                let inner = self.ternary()?;
                if !self.eat(")") {
                    return None;
                }
                Some(Expr::atom(format!("({})", inner.code), inner.ty))
            }
            Token::Op(_) => None,
        }
    }
}

fn resolve_operand(name: &str, ctx: &RenderContext) -> Option<(String, VarType)> {
    if let Ok(index) = name.parse::<usize>() {
        if index == 0 {
            return None;
        }
        let alias = ctx.resolve_positional(index)?;
        let ty = ctx.alias_type(&alias);
        return (!ty.is_array()).then_some((alias, ty));
    }
    if !is_identifier(name) {
        return None;
    }
    let alias = ctx.resolve_var(name)?;
    let ty = ctx.alias_type(&alias);
    (!ty.is_array()).then_some((alias, ty))
}

fn parse_expression(text: &str, ctx: &RenderContext) -> Option<Expr> {
    let tokens = tokenize(text)?;
    if tokens.is_empty() {
        return None;
    }
    let mut parser = Parser {
        tokens,
        pos: 0,
        ctx,
    };
    let expr = parser.ternary()?;
    (parser.pos == parser.tokens.len()).then_some(expr)
}

/// Renders an arithmetic expression as an Amber `Int` expression.
pub(super) fn render_arithmetic_int(text: &str, ctx: &RenderContext) -> Option<String> {
    let rendered = parse_expression(text, ctx)?.into_int().code;
    // Bash prints a negated zero as `0`.
    if !rendered.is_empty() && rendered.trim_start_matches('-').chars().all(|c| c == '0') {
        return Some("0".to_string());
    }
    // `$((x))` of an empty text variable is 0, while the cast keeps it empty.
    if rendered.starts_with('(') && rendered.ends_with(" as Int)") && !rendered[1..].contains('(') {
        return Some(format!("{rendered} + 0"));
    }
    Some(rendered)
}

/// Renders an arithmetic expression as an Amber `Bool` expression (the
/// command `((expr))` succeeds when the expression is non-zero).
pub(super) fn render_arithmetic_condition_expr(text: &str, ctx: &RenderContext) -> Option<String> {
    Some(parse_expression(text, ctx)?.into_bool().code)
}

/// Renders `$((expr))` as an Amber `Int` expression.
pub(super) fn parse_arithmetic_expansion(value: &str, ctx: &RenderContext) -> Option<String> {
    let inner = arithmetic_expansion_inner(value)?;
    render_arithmetic_int(inner, ctx)
}

/// Returns the expression inside `$((...))` when the whole value is a single
/// arithmetic expansion.
pub(super) fn arithmetic_expansion_inner(value: &str) -> Option<&str> {
    let inner = value.trim().strip_prefix("$((")?.strip_suffix("))")?;
    // Reject `$((a)) + $((b))`: the parentheses must stay balanced inside.
    let mut depth = 0isize;
    for ch in inner.chars() {
        match ch {
            '(' => depth += 1,
            ')' => {
                depth -= 1;
                if depth < 0 {
                    return None;
                }
            }
            _ => {}
        }
    }
    (depth == 0 && !inner.trim().is_empty()).then_some(inner.trim())
}

/// A translated arithmetic statement such as `((x += 2))`.
pub(super) struct ArithmeticAssignment {
    pub(super) raw_name: String,
    pub(super) value: String,
}

/// Renders arithmetic statements that assign a variable: `x = expr`,
/// `x op= expr`, `x++`, `++x`, `x--`, `--x`. The value is an `Int`
/// expression to assign to the variable.
pub(super) fn parse_arithmetic_assignment(
    expression: &str,
    ctx: &RenderContext,
) -> Option<ArithmeticAssignment> {
    let raw_name = arithmetic_assignment_target(expression)?;
    let compact: String = expression.chars().filter(|c| !c.is_whitespace()).collect();

    let current = || -> Option<String> {
        let (alias, ty) = resolve_operand(&raw_name, ctx)?;
        Some(match ty {
            VarType::Int => alias,
            _ => format!("({alias} as Int)"),
        })
    };

    let value = if compact == format!("{raw_name}++") || compact == format!("++{raw_name}") {
        format!("{} + 1", current()?)
    } else if compact == format!("{raw_name}--") || compact == format!("--{raw_name}") {
        format!("{} - 1", current()?)
    } else {
        let rest = expression.trim_start()[raw_name.len()..].trim_start();
        let (op, rhs) = ["+=", "-=", "*=", "/=", "%=", "="]
            .iter()
            .find_map(|op| rest.strip_prefix(op).map(|rhs| (*op, rhs)))?;
        let rhs = parse_expression(rhs, ctx)?.into_int();
        if op == "=" {
            rhs.code
        } else {
            let base = &op[..1];
            let min_prec = if matches!(base, "+" | "-") {
                PREC_MULTIPLICATIVE
            } else {
                PREC_UNARY
            };
            format!("{} {base} {}", current()?, rhs.wrapped(min_prec))
        }
    };

    Some(ArithmeticAssignment { raw_name, value })
}
