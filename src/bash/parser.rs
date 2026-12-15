use super::ast::*;
use super::rules;
use heraclitus_compiler::prelude::*;

pub fn parse(source: &str, path: Option<String>) -> Result<Program, String> {
    let mut compiler = Compiler::new("Bash", rules::get_rules());
    compiler.set_separator(SeparatorMode::Automatic("\\".to_string()));
    if let Some(path) = path.clone() {
        compiler.set_path(path);
    }
    let prepared = rewrite_legacy_arithmetic(&rewrite_heredocs(source));
    let protected = protect_literal_characters(&prepared);
    compiler.load(protected.as_str());

    let tokens = compiler
        .tokenize()
        .map_err(|(kind, pos)| lexer_error_to_string(kind, pos, &prepared))?;
    let tokens = tokens
        .into_iter()
        .map(|mut token| {
            token.word = restore_literal_characters(&token.word);
            token
        })
        .collect();
    let tokens = split_subshell_parens(split_compact_function_heads(merge_adjacent_tokens(tokens)));

    let mut module = ProgramModule::new();
    let mut meta = DefaultMetadata::new(tokens, path, Some(prepared.clone()));

    if let Err(failure) = module.parse(&mut meta) {
        return Err(failure_to_string(failure, &prepared));
    }

    consume_separators(&mut meta);
    if let Some(tok) = meta.get_current_token() {
        return Err(format!(
            "Unexpected token '{}' at {}:{}",
            tok.word, tok.pos.0, tok.pos.1
        ));
    }

    Ok(module.program)
}

#[derive(Debug, Clone)]
struct ProgramModule {
    program: Program,
}

impl SyntaxModule<DefaultMetadata> for ProgramModule {
    syntax_name!("Program");

    fn new() -> Self {
        Self {
            program: Program {
                statements: Vec::new(),
            },
        }
    }

    fn parse(&mut self, meta: &mut DefaultMetadata) -> SyntaxResult {
        self.program.statements = parse_program(meta, &[])?;
        Ok(())
    }
}

fn parse_program(meta: &mut DefaultMetadata, stop_words: &[&str]) -> Result<Vec<Command>, Failure> {
    let mut statements = Vec::new();
    loop {
        consume_separators(meta);

        let Some(word) = current_word(meta) else {
            break;
        };

        if stop_words.contains(&word.as_str()) {
            break;
        }

        let statement = parse_statement(meta)?;
        statements.push(statement);
    }
    Ok(statements)
}

fn parse_statement(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let mut node = parse_and_or(meta)?;

    if current_word(meta).as_deref() == Some("&") {
        meta.increment_index();
        consume_connector_separators(meta);
        node = Command::Background(Box::new(node));
    }

    Ok(node)
}

fn parse_and_or(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let mut node = parse_pipeline(meta)?;

    while let Some(word) = current_word(meta) {
        let connector = match word.as_str() {
            "&&" => Connector::And,
            "||" => Connector::Or,
            _ => break,
        };

        meta.increment_index();
        consume_connector_separators(meta);

        let right = parse_pipeline(meta)?;
        node = Command::Connection(Connection {
            left: Box::new(node),
            op: connector,
            right: Box::new(right),
        });
    }

    Ok(node)
}

fn parse_pipeline(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let mut node = parse_command_unit(meta)?;

    while let Some(word) = current_word(meta) {
        if word != "|" && word != "|&" {
            break;
        }
        // `a |& b` is `a 2>&1 | b`.
        if word == "|&" {
            node = match node {
                Command::Simple(mut simple) => {
                    simple.words.push("2>&1".to_string());
                    Command::Simple(simple)
                }
                Command::Redirect(inner, mut redirections) => {
                    redirections.push("2>&1".to_string());
                    Command::Redirect(inner, redirections)
                }
                other => Command::Redirect(Box::new(other), vec!["2>&1".to_string()]),
            };
        }

        meta.increment_index();
        consume_connector_separators(meta);

        let right = parse_command_unit(meta)?;
        node = Command::Connection(Connection {
            left: Box::new(node),
            op: Connector::Pipe,
            right: Box::new(right),
        });
    }

    Ok(node)
}

fn parse_command_unit(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let Some(word) = current_word(meta) else {
        return error!(meta, None, "Expected command");
    };

    // `! { cmd; }`, `! (( x ))`, `! [[ ... ]]` negate compound commands.
    if word == "!"
        && let Some(next) = peek_word(meta, 1)
        && (matches!(
            next.as_str(),
            "{" | "(" | "[[" | "if" | "while" | "until" | "for" | "case"
        ) || looks_like_arithmetic_command_start(&next))
    {
        meta.increment_index();
        let inner = parse_command_unit(meta)?;
        return Ok(Command::Not(Box::new(inner)));
    }

    let command = match word.as_str() {
        "if" => parse_if(meta)?,
        "while" | "until" => parse_while(meta)?,
        "(" => parse_subshell(meta)?,
        "for" | "select" => parse_for(meta)?,
        "case" => parse_case(meta)?,
        "function" => return parse_function_keyword(meta),
        "{" => parse_group(meta)?,
        _ => {
            if looks_like_arithmetic_command_start(&word) {
                parse_arithmetic(meta)?
            } else if looks_like_function(meta) {
                return parse_function_style(meta);
            } else {
                return parse_simple(meta);
            }
        }
    };

    parse_trailing_redirections(meta, command)
}

/// Redirections after a compound command (`done < file`, `} > log`).
fn parse_trailing_redirections(
    meta: &mut DefaultMetadata,
    command: Command,
) -> Result<Command, Failure> {
    let mut redirections = Vec::new();
    while let Some(word) = current_word(meta) {
        if !is_redirection_word(&word) {
            break;
        }
        meta.increment_index();
        let is_bare_operator = word
            .trim_start_matches(|c: char| c.is_ascii_digit())
            .chars()
            .all(|c| matches!(c, '<' | '>' | '&'));
        let mut redirection = word;
        if is_bare_operator && !redirection.ends_with('&') {
            let Some(target) = consume_grouped_word(meta, false) else {
                return error!(meta, None, "Expected redirection target");
            };
            redirection.push(' ');
            redirection.push_str(&target);
        }
        redirections.push(redirection);
    }

    if redirections.is_empty() {
        return Ok(command);
    }
    Ok(Command::Redirect(Box::new(command), redirections))
}

fn is_redirection_word(word: &str) -> bool {
    let rest = word.trim_start_matches(|c: char| c.is_ascii_digit());
    rest.starts_with('<') || rest.starts_with('>') || rest.starts_with("&>")
}

fn looks_like_arithmetic_command_start(word: &str) -> bool {
    word == "((" || word.starts_with("((")
}

fn parse_arithmetic(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let Some(first) = consume_word(meta) else {
        return error!(meta, None, "Expected arithmetic command");
    };

    let first_chunk = if first == "((" {
        ""
    } else if let Some(rest) = first.strip_prefix("((") {
        rest
    } else {
        return error!(meta, None, "Expected '((' in arithmetic command");
    };

    let mut expression = String::new();
    let mut nested_parens = 0usize;
    let mut closed = false;

    consume_arithmetic_chunk(
        meta,
        first_chunk,
        &mut expression,
        &mut nested_parens,
        &mut closed,
    )?;

    while !closed {
        let Some(word) = consume_word(meta) else {
            return error!(meta, None, "Unterminated arithmetic command");
        };

        consume_arithmetic_chunk(
            meta,
            &word,
            &mut expression,
            &mut nested_parens,
            &mut closed,
        )?;
    }

    if !closed {
        return error!(meta, None, "Unterminated arithmetic command");
    }

    Ok(Command::Arithmetic(ArithmeticCommand {
        expression: expression.trim().to_string(),
    }))
}

fn consume_arithmetic_chunk(
    meta: &mut DefaultMetadata,
    chunk: &str,
    expression: &mut String,
    nested_parens: &mut usize,
    closed: &mut bool,
) -> Result<(), Failure> {
    if chunk.is_empty() {
        return Ok(());
    }

    let chars: Vec<char> = chunk.chars().collect();
    let mut i = 0usize;
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;
    let mut current = String::new();

    while i < chars.len() {
        let ch = chars[i];

        if escaped {
            current.push(ch);
            escaped = false;
            i += 1;
            continue;
        }

        if ch == '\\' {
            current.push(ch);
            escaped = true;
            i += 1;
            continue;
        }

        if ch == '\'' && !in_double {
            in_single = !in_single;
            current.push(ch);
            i += 1;
            continue;
        }

        if ch == '"' && !in_single {
            in_double = !in_double;
            current.push(ch);
            i += 1;
            continue;
        }

        if !in_single && !in_double {
            if ch == '(' {
                *nested_parens += 1;
                current.push(ch);
                i += 1;
                continue;
            }

            if ch == ')' {
                if i + 1 < chars.len() && chars[i + 1] == ')' && *nested_parens == 0 {
                    append_arithmetic_segment(expression, current.trim());
                    *closed = true;

                    let trailing: String = chars[i + 2..].iter().collect();
                    if !trailing.trim().is_empty() {
                        return error!(meta, None, "Unexpected token after arithmetic close");
                    }
                    return Ok(());
                }

                *nested_parens = nested_parens.saturating_sub(1);
                current.push(ch);
                i += 1;
                continue;
            }
        }

        current.push(ch);
        i += 1;
    }

    append_arithmetic_segment(expression, current.trim());
    Ok(())
}

fn append_arithmetic_segment(expression: &mut String, segment: &str) {
    if segment.is_empty() {
        return;
    }

    // The lexer splits `|=` and `&=` into two tokens.
    let joins_operator = segment.starts_with('=')
        && ((expression.ends_with('|') && !expression.ends_with("||"))
            || (expression.ends_with('&') && !expression.ends_with("&&")));
    if !expression.is_empty() && !joins_operator {
        expression.push(' ');
    }
    expression.push_str(segment);
}

fn parse_case(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    expect_word(meta, "case")?;
    consume_separators(meta);

    let Some(word) = consume_grouped_word(meta, false) else {
        return error!(meta, None, "Expected case subject word");
    };

    consume_separators(meta);
    expect_word(meta, "in")?;

    let mut clauses = Vec::new();
    loop {
        consume_case_statement_separators(meta);

        if current_word(meta).as_deref() == Some("esac") {
            meta.increment_index();
            break;
        }

        let clause = parse_case_clause(meta)?;
        let is_end = clause.terminator == CaseClauseTerminator::End;
        clauses.push(clause);
        if is_end {
            break;
        }
    }

    Ok(Command::Case(CaseCommand { word, clauses }))
}

fn parse_case_clause(meta: &mut DefaultMetadata) -> Result<CaseClause, Failure> {
    let patterns = parse_case_patterns(meta)?;
    let (body, terminator) = parse_case_clause_body(meta)?;
    Ok(CaseClause {
        patterns,
        body,
        terminator,
    })
}

fn parse_case_patterns(meta: &mut DefaultMetadata) -> Result<Vec<String>, Failure> {
    consume_case_statement_separators(meta);

    let mut patterns = Vec::new();
    let mut current = String::new();
    let mut consumed_any = false;

    loop {
        let Some(mut token) = consume_word(meta) else {
            return error!(meta, None, "Unterminated case pattern list");
        };

        if !consumed_any {
            if token == "(" {
                consumed_any = true;
                continue;
            }
            if let Some(stripped) = token.strip_prefix('(') {
                token = stripped.to_string();
            }
        }

        consumed_any = true;

        let mut reached_end = false;
        if token == ")" {
            token.clear();
            reached_end = true;
        } else if let Some(stripped) = token.strip_suffix(')') {
            token = stripped.to_string();
            reached_end = true;
        }

        if token == "|" {
            if current.trim().is_empty() {
                return error!(meta, None, "Invalid empty case pattern");
            }
            patterns.push(current.trim().to_string());
            current.clear();
        } else if !token.is_empty() {
            if !current.is_empty() {
                current.push(' ');
            }
            current.push_str(&token);
        }

        if reached_end {
            if !current.trim().is_empty() {
                patterns.push(current.trim().to_string());
            }
            break;
        }
    }

    if patterns.is_empty() {
        return error!(meta, None, "Expected at least one case pattern");
    }

    Ok(patterns)
}

fn parse_case_clause_body(
    meta: &mut DefaultMetadata,
) -> Result<(Vec<Command>, CaseClauseTerminator), Failure> {
    let mut body = Vec::new();

    loop {
        consume_case_statement_separators(meta);

        if let Some(term) = consume_case_clause_terminator(meta) {
            return Ok((body, term));
        }

        if current_word(meta).as_deref() == Some("esac") {
            meta.increment_index();
            return Ok((body, CaseClauseTerminator::End));
        }

        let statement = parse_statement(meta)?;
        body.push(statement);
    }
}

fn consume_case_statement_separators(meta: &mut DefaultMetadata) {
    loop {
        let Some(word) = current_word(meta) else {
            return;
        };

        if word == "\n" {
            meta.increment_index();
            continue;
        }

        if is_comment(&word) {
            skip_comment(meta);
            continue;
        }

        if word == ";" {
            let index = meta.get_index();
            let starts_operator = match (meta.get_token_at(index), meta.get_token_at(index + 1)) {
                (Some(current), Some(next)) => {
                    matches!(next.word.as_str(), ";" | "&") && next.start == current.start + 1
                }
                _ => false,
            };
            if !starts_operator {
                meta.increment_index();
                continue;
            }
        }

        return;
    }
}

fn consume_case_clause_terminator(meta: &mut DefaultMetadata) -> Option<CaseClauseTerminator> {
    let current = current_word(meta)?;

    if current == ";;" {
        meta.increment_index();
        return Some(CaseClauseTerminator::Break);
    }
    if current == ";&" {
        meta.increment_index();
        return Some(CaseClauseTerminator::Fallthrough);
    }
    if current == ";;&" {
        meta.increment_index();
        return Some(CaseClauseTerminator::TestNext);
    }

    if current != ";" {
        return None;
    }

    // The lexer splits `;;&` into `;`, `;` and `&`; only touching tokens
    // form one operator (`echo a; ;&` is `;` followed by `;&`).
    let index = meta.get_index();
    let mut operator = String::new();
    let mut end = None::<usize>;
    let mut count = 0usize;
    while let Some(token) = meta.get_token_at(index + count) {
        if !matches!(token.word.as_str(), ";" | "&")
            || end.is_some_and(|end| end != token.start)
            || count == 3
        {
            break;
        }
        end = Some(token.start + 1);
        operator.push_str(&token.word);
        count += 1;
    }
    let (terminator, length) = if operator.starts_with(";;&") {
        (CaseClauseTerminator::TestNext, 3)
    } else if operator.starts_with(";;") {
        (CaseClauseTerminator::Break, 2)
    } else if operator.starts_with(";&") {
        (CaseClauseTerminator::Fallthrough, 2)
    } else {
        return None;
    };
    for _ in 0..length {
        meta.increment_index();
    }
    Some(terminator)
}

fn parse_if(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    expect_word(meta, "if")?;
    let command = parse_if_tail(meta)?;
    Ok(Command::If(command))
}

fn parse_if_tail(meta: &mut DefaultMetadata) -> Result<IfCommand, Failure> {
    let condition = parse_condition_list(meta, "then")?;
    expect_word(meta, "then")?;

    let then_body = parse_program(meta, &["else", "elif", "fi"])?;

    let else_body = match current_word(meta).as_deref() {
        Some("else") => {
            meta.increment_index();
            let body = parse_program(meta, &["fi"])?;
            expect_word(meta, "fi")?;
            Some(body)
        }
        Some("elif") => {
            meta.increment_index();
            let nested = parse_if_tail(meta)?;
            Some(vec![Command::If(nested)])
        }
        _ => {
            expect_word(meta, "fi")?;
            None
        }
    };

    Ok(IfCommand {
        condition: Box::new(condition),
        then_body,
        else_body,
    })
}

/// `if a; b; then` / `while a; b; do`: the last command decides.
fn parse_condition_list(meta: &mut DefaultMetadata, end: &str) -> Result<Command, Failure> {
    consume_separators(meta);
    let mut commands = vec![parse_statement(meta)?];
    consume_separators(meta);
    while current_word(meta).is_some_and(|word| word != end) {
        commands.push(parse_statement(meta)?);
        consume_separators(meta);
    }
    Ok(if commands.len() == 1 {
        commands.remove(0)
    } else {
        Command::Group(commands)
    })
}

fn parse_while(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let until = current_word(meta).as_deref() == Some("until");
    expect_word(meta, if until { "until" } else { "while" })?;
    consume_separators(meta);

    let condition = parse_condition_list(meta, "do")?;
    expect_word(meta, "do")?;

    let body = parse_program(meta, &["done"])?;
    expect_word(meta, "done")?;

    Ok(Command::While(WhileCommand {
        until,
        condition: Box::new(condition),
        body,
    }))
}

fn parse_for(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let select = current_word(meta).as_deref() == Some("select");
    expect_word(meta, if select { "select" } else { "for" })?;
    consume_separators(meta);

    if !select && is_c_style_for_start(meta) {
        return parse_c_style_for(meta);
    }

    let Some(name) = consume_word(meta) else {
        return error!(meta, None, "Expected loop variable name");
    };

    if !is_identifier(&name) {
        return error!(meta, None, format!("Invalid loop variable name '{name}'"));
    }

    // `for name; do` loops over the positional parameters.
    let has_separator = consume_separators(meta) > 0;
    if current_word(meta).as_deref() == Some("do") && has_separator {
        meta.increment_index();
        let body = parse_program(meta, &["done"])?;
        expect_word(meta, "done")?;
        return Ok(Command::For(ForCommand {
            select,
            variable: name,
            items: vec!["\"$@\"".to_string()],
            body,
        }));
    }
    expect_word(meta, "in")?;

    let mut items = Vec::new();
    loop {
        let Some(word) = current_word(meta) else {
            return error!(meta, None, "Unterminated for loop");
        };

        if is_separator(&word) || word == "do" {
            break;
        }

        items.push(consume_grouped_word(meta, false).unwrap_or(word));
    }

    consume_separators(meta);
    expect_word(meta, "do")?;

    let body = parse_program(meta, &["done"])?;
    expect_word(meta, "done")?;

    Ok(Command::For(ForCommand {
        select,
        variable: name,
        items,
        body,
    }))
}

fn is_c_style_for_start(meta: &DefaultMetadata) -> bool {
    current_word(meta)
        .as_deref()
        .map(|word| word == "((" || word.starts_with("(("))
        .unwrap_or(false)
}

fn parse_c_style_for(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let mut init_tokens = Vec::new();
    let mut cond_tokens = Vec::new();
    let mut update_tokens = Vec::new();

    if let Some(seed) = consume_c_style_for_open(meta)? {
        init_tokens.push(seed);
    }
    collect_c_style_for_segment(meta, &mut init_tokens, CStyleSegmentDelimiter::Semicolon)?;
    collect_c_style_for_segment(meta, &mut cond_tokens, CStyleSegmentDelimiter::Semicolon)?;
    collect_c_style_for_segment(meta, &mut update_tokens, CStyleSegmentDelimiter::Close)?;

    consume_separators(meta);
    expect_word(meta, "do")?;
    let body = parse_program(meta, &["done"])?;
    expect_word(meta, "done")?;

    Ok(Command::CStyleFor(CStyleForCommand {
        init: normalize_c_style_segment(&init_tokens),
        condition: normalize_c_style_segment(&cond_tokens),
        update: normalize_c_style_segment(&update_tokens),
        body,
    }))
}

fn consume_c_style_for_open(meta: &mut DefaultMetadata) -> Result<Option<String>, Failure> {
    let Some(word) = consume_word(meta) else {
        return error!(meta, None, "Expected '((' in C-style for loop");
    };

    if word == "((" {
        return Ok(None);
    }

    if let Some(rest) = word.strip_prefix("((") {
        if rest.is_empty() {
            return Ok(None);
        }
        return Ok(Some(rest.to_string()));
    }

    error!(meta, None, "Expected '((' in C-style for loop")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum CStyleSegmentDelimiter {
    Semicolon,
    Close,
}

fn collect_c_style_for_segment(
    meta: &mut DefaultMetadata,
    out: &mut Vec<String>,
    delimiter: CStyleSegmentDelimiter,
) -> Result<(), Failure> {
    loop {
        let Some(word) = current_word(meta) else {
            return error!(meta, None, "Unterminated C-style for loop");
        };

        match delimiter {
            CStyleSegmentDelimiter::Semicolon => {
                if word == ";" {
                    meta.increment_index();
                    return Ok(());
                }
            }
            CStyleSegmentDelimiter::Close => {
                if word == "))" {
                    meta.increment_index();
                    return Ok(());
                }
                if let Some(prefix) = word.strip_suffix("))") {
                    if !prefix.is_empty() {
                        out.push(prefix.to_string());
                    }
                    meta.increment_index();
                    return Ok(());
                }
            }
        }

        out.push(word);
        meta.increment_index();
    }
}

fn normalize_c_style_segment(tokens: &[String]) -> String {
    tokens.join(" ")
}

fn parse_function_keyword(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    expect_word(meta, "function")?;
    consume_separators(meta);

    let Some(word) = consume_word(meta) else {
        return error!(meta, None, "Expected function name");
    };
    let name = word.strip_suffix("()").unwrap_or(&word).to_string();

    if !is_function_name(&name) {
        return error!(meta, None, format!("Invalid function name '{name}'"));
    }

    if current_word(meta).as_deref() == Some("()") {
        meta.increment_index();
    }

    consume_separators(meta);
    let body = parse_function_body(meta)?;

    Ok(Command::Function(FunctionDef { name, body }))
}

fn parse_function_style(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let Some(token) = consume_word(meta) else {
        return error!(meta, None, "Expected function name");
    };

    let name = if let Some(name) = token.strip_suffix("()") {
        name.to_string()
    } else if current_word(meta).as_deref() == Some("()") {
        meta.increment_index();
        token
    } else {
        return error!(meta, None, "Expected function declaration");
    };

    if !is_function_name(&name) {
        return error!(meta, None, format!("Invalid function name '{name}'"));
    }

    consume_separators(meta);
    let body = parse_function_body(meta)?;

    Ok(Command::Function(FunctionDef { name, body }))
}

/// `{ ...; }` or `( ... )`, optionally followed by redirections that apply
/// whenever the function runs.
fn parse_function_body(meta: &mut DefaultMetadata) -> Result<Vec<Command>, Failure> {
    let body = if current_word(meta).as_deref() == Some("(") {
        vec![parse_subshell(meta)?]
    } else {
        parse_block_in_braces(meta, "function body")?
    };
    match parse_trailing_redirections(meta, Command::Group(body))? {
        Command::Group(body) => Ok(body),
        redirected => Ok(vec![redirected]),
    }
}

/// Bash accepts function names such as `util::join` or `my-fn`.
fn is_function_name(text: &str) -> bool {
    !text.is_empty()
        && !text.chars().all(|c| c.is_ascii_digit())
        && text
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | ':' | '-' | '.' | '@' | '+'))
}

fn parse_subshell(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    expect_word(meta, "(")?;
    let body = parse_program(meta, &[")"])?;
    if current_word(meta).as_deref() != Some(")") {
        return error!(meta, None, "Unterminated subshell");
    }
    meta.increment_index();
    Ok(Command::Subshell(body))
}

fn parse_group(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let body = parse_block_in_braces(meta, "group")?;
    Ok(Command::Group(body))
}

fn parse_block_in_braces(
    meta: &mut DefaultMetadata,
    block_name: &str,
) -> Result<Vec<Command>, Failure> {
    expect_word(meta, "{")?;
    let body = parse_program(meta, &["}"])?;
    if current_word(meta).as_deref() != Some("}") {
        return error!(meta, None, format!("Unterminated {block_name}"));
    }
    meta.increment_index();
    Ok(body)
}

fn parse_simple(meta: &mut DefaultMetadata) -> Result<Command, Failure> {
    let mut words: Vec<String> = Vec::new();
    // Inside `[[ ... ]]`, `&&`, `||` and parentheses are part of the test.
    let mut in_conditional = false;

    while let Some(token) = meta.get_current_token() {
        if in_conditional {
            in_conditional = token.word != "]]";
            if token.word == "\n" || token.word == "(" || token.word == ")" {
                meta.increment_index();
                if token.word != "\n" {
                    words.push(token.word);
                }
                continue;
            }
            // `$((n + 1))` is one word.
            if let Some(word) = consume_grouped_word(meta, false) {
                words.push(word);
            }
            continue;
        }
        if words.is_empty() && token.word == "[[" {
            in_conditional = true;
            meta.increment_index();
            words.push(token.word);
            continue;
        }
        if is_simple_stop(&token.word) || is_comment(&token.word) {
            break;
        }
        // `arr[i * 2]=x` is one assignment word although it contains spaces.
        let assignment_position = words.iter().all(|word| is_assignment_word(word));
        let Some(word) = consume_grouped_word(meta, assignment_position) else {
            break;
        };
        words.push(word);
    }

    if words.is_empty() {
        return error!(meta, meta.get_current_token(), "Expected command");
    }

    Ok(Command::Simple(SimpleCommand { words }))
}

fn is_assignment_word(word: &str) -> bool {
    word.split_once('=').is_some_and(|(name, _)| {
        let name = name.trim_end_matches('+');
        let name = name.split_once('[').map(|(name, _)| name).unwrap_or(name);
        is_identifier(name)
    })
}

/// Consumes one word. Words with unbalanced parentheses (`$(cmd arg`,
/// `$((a + b`, `arr=(a b`, `*.@(c|h)`) continue until the parentheses close;
/// in assignment position the same holds for an element subscript
/// (`arr[i * 2]=x`). A grouped word is taken verbatim from the source to keep
/// its exact spacing.
fn consume_grouped_word(meta: &mut DefaultMetadata, assignment_position: bool) -> Option<String> {
    let token = meta.get_current_token()?;
    meta.increment_index();

    let subscript_open = assignment_position
        && token
            .word
            .split_once('[')
            .is_some_and(|(name, _)| is_identifier(name));
    let mut depth = paren_balance(&token.word).max(0);
    // `${v%% *}` and `arr[i * 2]=x` are single words despite the spaces.
    let mut open = Brackets::default();
    open.scan(&token.word, subscript_open);
    let mut last = token.clone();
    while depth > 0 || open.is_open() {
        let Some(next) = meta.get_current_token() else {
            break;
        };
        if depth == 0 && is_simple_stop(&next.word) {
            break;
        }
        meta.increment_index();
        depth = (depth + paren_balance(&next.word)).max(0);
        open.scan(&next.word, subscript_open);
        last = next;
    }

    Some(if last.start == token.start {
        token.word
    } else {
        source_slice(meta, token.start, last.start + last.word.chars().count())
            .unwrap_or(token.word)
    })
}

fn source_slice(meta: &DefaultMetadata, start: usize, end: usize) -> Option<String> {
    let code = meta.code.as_ref()?;
    Some(
        code.chars()
            .skip(start)
            .take(end.saturating_sub(start))
            .collect(),
    )
}

fn skip_comment(meta: &mut DefaultMetadata) {
    while let Some(word) = current_word(meta) {
        meta.increment_index();
        if word == "\n" {
            break;
        }
    }
}

fn consume_separators(meta: &mut DefaultMetadata) -> usize {
    let mut consumed = 0;
    while let Some(word) = current_word(meta) {
        if is_separator(&word) {
            meta.increment_index();
            consumed += 1;
        } else if is_comment(&word) {
            skip_comment(meta);
            consumed += 1;
        } else {
            break;
        }
    }
    consumed
}

fn consume_connector_separators(meta: &mut DefaultMetadata) {
    while let Some(word) = current_word(meta) {
        if word == "\n" {
            meta.increment_index();
        } else if is_comment(&word) {
            skip_comment(meta);
        } else {
            break;
        }
    }
}

fn expect_word(meta: &mut DefaultMetadata, expected: &str) -> Result<(), Failure> {
    if token(meta, expected).is_ok() {
        return Ok(());
    }
    error!(
        meta,
        meta.get_current_token(),
        format!("Expected '{expected}'")
    )
}

fn current_word(meta: &DefaultMetadata) -> Option<String> {
    meta.get_current_token().map(|token| token.word)
}

fn consume_word(meta: &mut DefaultMetadata) -> Option<String> {
    let token = meta.get_current_token();
    if token.is_some() {
        meta.increment_index();
    }
    token.map(|tok| tok.word)
}

fn peek_word(meta: &DefaultMetadata, offset: usize) -> Option<String> {
    meta.get_token_at(meta.get_index() + offset)
        .map(|tok| tok.word)
}

fn looks_like_function(meta: &DefaultMetadata) -> bool {
    let Some(first) = current_word(meta) else {
        return false;
    };

    if let Some(name) = first.strip_suffix("()") {
        return is_function_name(name);
    }

    if !is_function_name(&first) {
        return false;
    }

    matches!(meta.get_token_at(meta.get_index() + 1), Some(tok) if tok.word == "()")
}

fn is_identifier(text: &str) -> bool {
    let mut chars = text.chars();
    let Some(first) = chars.next() else {
        return false;
    };

    if !(first.is_ascii_alphabetic() || first == '_') {
        return false;
    }

    chars.all(|c| c.is_ascii_alphanumeric() || c == '_')
}

fn is_separator(word: &str) -> bool {
    matches!(word, ";" | "\n")
}

fn is_comment(word: &str) -> bool {
    word.starts_with('#')
}

fn is_simple_stop(word: &str) -> bool {
    is_separator(word) || matches!(word, "|" | "|&" | "&&" | "||" | "&" | ")")
}

/// The lexer splits words on quotes and operator symbols, which loses Bash word
/// boundaries (`"a"b'c'` is a single word, `2>&1` is a single redirection).
/// Rejoin tokens that touch each other in the source, except for control
/// operators that always delimit commands. A backslash-newline line
/// continuation is dropped entirely.
fn merge_adjacent_tokens(tokens: Vec<Token>) -> Vec<Token> {
    let mut merged: Vec<Token> = Vec::with_capacity(tokens.len());
    let mut iter = tokens.into_iter().peekable();

    while let Some(token) = iter.next() {
        if token.word == "\\"
            && iter
                .peek()
                .is_some_and(|next| next.word == "\n" && next.start == token_end(&token))
        {
            iter.next();
            continue;
        }

        if let Some(previous) = merged.last_mut()
            && token_end(previous) == token.start
            && is_mergeable_token(&previous.word)
            && is_mergeable_token(&token.word)
        {
            previous.word.push_str(&token.word);
            continue;
        }

        merged.push(token);
    }

    merged
}

/// `f(){` (no space before the brace) is a function head and a `{`.
fn split_compact_function_heads(tokens: Vec<Token>) -> Vec<Token> {
    let mut result = Vec::with_capacity(tokens.len());
    for token in tokens {
        if let Some(name) = token.word.strip_suffix("(){")
            && is_function_name(name)
        {
            let head_length = name.chars().count() + 2;
            result.push(Token {
                word: format!("{name}()"),
                pos: token.pos,
                start: token.start,
            });
            result.push(Token {
                word: "{".to_string(),
                pos: (token.pos.0, token.pos.1 + head_length),
                start: token.start + head_length,
            });
            continue;
        }
        result.push(token);
    }
    result
}

fn token_end(token: &Token) -> usize {
    token.start + token.word.chars().count()
}

fn is_mergeable_token(word: &str) -> bool {
    !matches!(word, ";" | "|" | "&" | "&&" | "||" | "\n") && !is_comment(word)
}

/// Splits the parentheses of subshells (`(cd dir; make)`) into separate
/// tokens. The lexer does not treat `(` and `)` as operators because they are
/// part of many words (`$(...)`, `arr=(...)`, `((...))`, `name()`), so they are
/// only split when they open a command or close an open subshell.
fn split_subshell_parens(tokens: Vec<Token>) -> Vec<Token> {
    let mut result: Vec<Token> = Vec::with_capacity(tokens.len());
    let mut subshell_depth = 0usize;
    let mut case_depth = 0usize;
    let mut command_start = true;
    // Parentheses group conditions inside `[[ ... ]]`.
    let mut in_conditional = false;

    for mut token in tokens {
        if in_conditional {
            in_conditional = token.word != "]]";
            command_start = false;
            result.push(token);
            continue;
        }
        if command_start && token.word == "[[" {
            in_conditional = true;
            command_start = false;
            result.push(token);
            continue;
        }
        if command_start && token.word.starts_with('(') && !token.word.starts_with("((") {
            subshell_depth += 1;
            let rest = token.word[1..].to_string();
            result.push(Token {
                word: "(".to_string(),
                pos: token.pos,
                start: token.start,
            });
            if rest.is_empty() {
                continue;
            }
            token = Token {
                word: rest,
                pos: (token.pos.0, token.pos.1 + 1),
                start: token.start + 1,
            };
        }

        match token.word.as_str() {
            "case" if command_start => case_depth += 1,
            "esac" => case_depth = case_depth.saturating_sub(1),
            _ => {}
        }

        let mut closing = 0usize;
        if subshell_depth > 0 && case_depth == 0 {
            let mut balance = paren_balance(&token.word);
            while balance < 0 && token.word.ends_with(')') && closing < subshell_depth {
                token.word.pop();
                balance += 1;
                closing += 1;
            }
        }

        let word = token.word.clone();
        if !word.is_empty() {
            result.push(token.clone());
        }
        for _ in 0..closing {
            subshell_depth -= 1;
            result.push(Token {
                word: ")".to_string(),
                pos: token.pos,
                start: token.start + word.chars().count(),
            });
        }

        command_start = closing == 0
            && (matches!(
                word.as_str(),
                ";" | "\n"
                    | "|"
                    | "&&"
                    | "||"
                    | "&"
                    | "then"
                    | "do"
                    | "else"
                    | "elif"
                    | "{"
                    | "!"
                    | "if"
                    | "while"
                    | "until"
                    | "time"
            ) || (closing == 0 && word.is_empty()));
        if closing > 0 {
            command_start = false;
        }
    }

    result
}

/// Unclosed `${` expansions and `[` subscripts outside of quotes.
#[derive(Default)]
struct Brackets {
    braces: usize,
    subscripts: usize,
}

impl Brackets {
    fn is_open(&self) -> bool {
        self.braces > 0 || self.subscripts > 0
    }

    fn scan(&mut self, word: &str, subscripts: bool) {
        let chars: Vec<char> = word.chars().collect();
        let mut in_single = false;
        let mut in_double = false;
        let mut i = 0usize;
        while i < chars.len() {
            let ch = chars[i];
            match ch {
                '\\' if !in_single => i += 1,
                '\'' if !in_double => in_single = !in_single,
                '"' if !in_single => in_double = !in_double,
                '$' if !in_single && chars.get(i + 1) == Some(&'{') => {
                    self.braces += 1;
                    i += 1;
                }
                '}' if !in_single && self.braces > 0 => self.braces -= 1,
                '[' if subscripts && !in_single && !in_double => self.subscripts += 1,
                ']' if subscripts && !in_single && !in_double && self.subscripts > 0 => {
                    self.subscripts -= 1
                }
                _ => {}
            }
            i += 1;
        }
    }
}

/// Counts unquoted parentheses: `(` adds one, `)` removes one.
fn paren_balance(word: &str) -> isize {
    let mut balance = 0isize;
    let mut in_single = false;
    let mut in_double = false;
    let mut escaped = false;
    for ch in word.chars() {
        if escaped {
            escaped = false;
            continue;
        }
        match ch {
            '\\' if !in_single => escaped = true,
            '\'' if !in_double => in_single = !in_single,
            '"' if !in_single => in_double = !in_double,
            '(' if !in_single && !in_double => balance += 1,
            ')' if !in_single && !in_double => balance -= 1,
            _ => {}
        }
    }
    balance
}

/// Rewrites the deprecated `$[expr]` arithmetic expansion to `$((expr))`.
fn rewrite_legacy_arithmetic(source: &str) -> String {
    if !source.contains("$[") {
        return source.to_string();
    }
    let chars: Vec<char> = source.chars().collect();
    let mut out = String::with_capacity(source.len());
    let mut in_single = false;
    let mut in_double = false;
    let mut i = 0usize;
    while i < chars.len() {
        let ch = chars[i];
        if in_single {
            in_single = ch != '\'';
            out.push(ch);
            i += 1;
            continue;
        }
        match ch {
            '\\' => {
                out.extend(chars.get(i..i + 2).unwrap_or(&chars[i..]));
                i += 2;
                continue;
            }
            '\'' if !in_double => in_single = true,
            '"' => in_double = !in_double,
            '$' if chars.get(i + 1) == Some(&'[') => {
                let mut depth = 0usize;
                let mut end = None;
                for (offset, &inner) in chars[i + 1..].iter().enumerate() {
                    match inner {
                        '[' => depth += 1,
                        ']' => {
                            depth -= 1;
                            if depth == 0 {
                                end = Some(i + 1 + offset);
                                break;
                            }
                        }
                        '\n' => break,
                        _ => {}
                    }
                }
                if let Some(end) = end {
                    out.push_str("$((");
                    out.extend(&chars[i + 2..end]);
                    out.push_str("))");
                    i = end + 1;
                    continue;
                }
            }
            _ => {}
        }
        out.push(ch);
        i += 1;
    }
    out
}

/// First private-use character used to hide characters from the lexer.
const PROTECTED_BASE: u32 = 0xE000;

/// The lexer knows nothing about Bash quoting rules: it treats `\` as an
/// escape inside single quotes, splits escaped operators (`\;`, `\|`,
/// `\ `) and opens quote regions inside comments. Characters that are
/// literal in Bash are replaced with private-use placeholders (one character
/// each, so token positions stay valid) and restored after lexing.
fn protect_literal_characters(source: &str) -> String {
    let protect = |ch: char| char::from_u32(PROTECTED_BASE + ch as u32).unwrap_or(ch);
    let chars: Vec<char> = source.chars().collect();
    let mut out = String::with_capacity(source.len());
    let mut i = 0usize;
    let mut in_double = false;
    let mut in_backtick = false;
    // Depth of `${...}` expansions outside of double quotes: operators in
    // them (`${s//&/&amp;}`) are literal characters.
    let mut brace_depth = 0usize;

    while i < chars.len() {
        let ch = chars[i];
        if brace_depth > 0 && !in_double {
            match ch {
                '}' => brace_depth -= 1,
                '{' if i > 0 && chars[i - 1] == '$' => brace_depth += 1,
                '&' | '|' | ';' | '<' | '>' | ' ' | '\t' => {
                    out.push(protect(ch));
                    i += 1;
                    continue;
                }
                _ => {}
            }
        } else if ch == '{' && i > 0 && chars[i - 1] == '$' && !in_double && !in_backtick {
            brace_depth = 1;
        }
        let at_word_start = i == 0
            || chars[i - 1].is_whitespace()
            || matches!(chars[i - 1], ';' | '|' | '&' | '(' | ')');
        match ch {
            '\\' => {
                out.push(ch);
                if let Some(&next) = chars.get(i + 1) {
                    let quoted = in_double || in_backtick;
                    if !quoted
                        && next != '\n'
                        && (next.is_whitespace() || matches!(next, ';' | '|' | '&' | '<' | '>'))
                    {
                        out.push(protect(next));
                    } else {
                        out.push(next);
                    }
                }
                i += 2;
                continue;
            }
            // `"$(cmd "a;b")"`: quotes inside a substitution nest, which the
            // lexer cannot see; hide them so the outer string stays one region.
            '$' if in_double && chars.get(i + 1) == Some(&'(') => {
                out.push_str("$(");
                i += 2;
                let mut depth = 1usize;
                let mut inner_single = false;
                let mut inner_double = false;
                while i < chars.len() && depth > 0 {
                    let inner = chars[i];
                    match inner {
                        '\\' if !inner_single => {
                            out.push(inner);
                            if let Some(&next) = chars.get(i + 1) {
                                out.push(if matches!(next, '"' | '\'' | '`') {
                                    protect(next)
                                } else {
                                    next
                                });
                            }
                            i += 2;
                            continue;
                        }
                        '\'' if !inner_double => inner_single = !inner_single,
                        '"' if !inner_single => inner_double = !inner_double,
                        '(' if !inner_single && !inner_double => depth += 1,
                        ')' if !inner_single && !inner_double => depth -= 1,
                        _ => {}
                    }
                    out.push(if matches!(inner, '"' | '\'' | '`') {
                        protect(inner)
                    } else {
                        inner
                    });
                    i += 1;
                }
                continue;
            }
            // An unquoted `$(...)` is one word, however much shell code it
            // contains (`$(case x in a) echo A;; esac)`).
            '$' if !in_double
                && !in_backtick
                && chars.get(i + 1) == Some(&'(')
                && chars.get(i + 2) != Some(&'(') =>
            {
                if let Some(end) = find_substitution_end(&chars, i + 2) {
                    out.push_str("$(");
                    for &inner in &chars[i + 2..end] {
                        out.push(
                            if inner.is_whitespace()
                                || matches!(
                                    inner,
                                    ';' | '|'
                                        | '&'
                                        | '<'
                                        | '>'
                                        | '('
                                        | ')'
                                        | '\''
                                        | '"'
                                        | '`'
                                        | '#'
                                )
                            {
                                protect(inner)
                            } else {
                                inner
                            },
                        );
                    }
                    out.push(')');
                    i = end + 1;
                    continue;
                }
            }
            '"' if !in_backtick => in_double = !in_double,
            '`' if !in_double => in_backtick = !in_backtick,
            '\'' if !in_double && !in_backtick => {
                let ansi_c = i > 0 && chars[i - 1] == '$';
                out.push(ch);
                i += 1;
                while i < chars.len() {
                    let inner = chars[i];
                    if ansi_c && inner == '\\' {
                        out.push(inner);
                        if let Some(&next) = chars.get(i + 1) {
                            out.push(next);
                        }
                        i += 2;
                        continue;
                    }
                    if inner == '\'' {
                        break;
                    }
                    out.push(if inner == '\\' { protect(inner) } else { inner });
                    i += 1;
                }
                if i < chars.len() {
                    out.push('\'');
                    i += 1;
                }
                continue;
            }
            '#' if !in_double && !in_backtick && at_word_start => {
                while i < chars.len() && chars[i] != '\n' {
                    let inner = chars[i];
                    out.push(if matches!(inner, '\'' | '"' | '`' | '\\') {
                        protect(inner)
                    } else {
                        inner
                    });
                    i += 1;
                }
                continue;
            }
            _ => {}
        }
        out.push(ch);
        i += 1;
    }

    out
}

/// Index of the `)` closing a command substitution whose code starts at
/// `start`. Parentheses in quotes and the `)` ending `case` patterns do not
/// count.
fn find_substitution_end(chars: &[char], start: usize) -> Option<usize> {
    let is_boundary = |index: usize| {
        index == 0
            || chars
                .get(index)
                .is_none_or(|c| c.is_whitespace() || matches!(c, ';' | '(' | ')' | '|' | '&'))
    };
    let word_at = |index: usize, word: &str| {
        let length = word.chars().count();
        chars.len() >= index + length
            && chars[index..index + length]
                .iter()
                .copied()
                .eq(word.chars())
            && (index == 0 || is_boundary(index - 1))
            && is_boundary(index + length)
    };
    let mut depth = 1usize;
    let mut cases: Vec<usize> = Vec::new();
    let mut in_single = false;
    let mut in_double = false;
    let mut i = start;
    while i < chars.len() {
        let ch = chars[i];
        if in_single {
            in_single = ch != '\'';
            i += 1;
            continue;
        }
        match ch {
            '\\' => {
                i += 2;
                continue;
            }
            '\'' if !in_double => in_single = true,
            '"' => in_double = !in_double,
            _ if in_double => {}
            '(' => depth += 1,
            ')' => {
                if cases.last() == Some(&depth) {
                    // The end of a `case` pattern.
                } else {
                    depth -= 1;
                    if depth == 0 {
                        return Some(i);
                    }
                }
            }
            'c' if word_at(i, "case") => cases.push(depth),
            'e' if word_at(i, "esac") => {
                cases.pop();
            }
            _ => {}
        }
        i += 1;
    }
    None
}

fn restore_literal_characters(word: &str) -> String {
    word.chars()
        .map(|ch| {
            let code = ch as u32;
            if (PROTECTED_BASE..PROTECTED_BASE + 0x80).contains(&code) {
                char::from_u32(code - PROTECTED_BASE).unwrap_or(ch)
            } else {
                ch
            }
        })
        .collect()
}

struct PendingHeredoc {
    strip_tabs: bool,
    quoted: bool,
    delimiter: String,
    marker: String,
}

/// Replaces here-documents with equivalent here-strings so that the body is
/// never seen by the lexer (heredoc bodies may contain unbalanced quotes).
/// `cat <<EOF\nhi $x\nEOF` becomes `cat <<<"hi $x"`.
fn rewrite_heredocs(source: &str) -> String {
    if !source.contains("<<") {
        return source.to_string();
    }

    let lines: Vec<&str> = source.split_inclusive('\n').collect();
    let mut out = String::with_capacity(source.len());
    let mut index = 0usize;
    let mut in_single = false;
    let mut in_double = false;

    while index < lines.len() {
        let line = lines[index];
        index += 1;

        let (rewritten, pending) = scan_heredoc_operators(line, &mut in_single, &mut in_double);
        if pending.is_empty() {
            out.push_str(line);
            continue;
        }

        let mut rewritten = rewritten;
        for heredoc in pending {
            let mut body = String::new();
            while index < lines.len() {
                let body_line = lines[index];
                index += 1;
                let content = body_line.trim_end_matches('\n');
                let content = if heredoc.strip_tabs {
                    content.trim_start_matches('\t')
                } else {
                    content
                };
                if content == heredoc.delimiter {
                    break;
                }
                body.push_str(content);
                body.push('\n');
            }
            let replacement = heredoc_to_herestring(&body, heredoc.quoted);
            rewritten = rewritten.replacen(&heredoc.marker, &replacement, 1);
        }
        out.push_str(&rewritten);
    }

    out
}

fn heredoc_to_herestring(body: &str, quoted: bool) -> String {
    if body.is_empty() {
        return "</dev/null".to_string();
    }
    let content = body.strip_suffix('\n').unwrap_or(body);
    if quoted {
        format!("<<<'{}'", content.replace('\'', "'\\''"))
    } else {
        format!("<<<\"{}\"", unquoted_heredoc_to_double_quoted(content))
    }
}

/// In an unquoted heredoc a backslash only escapes `$`, `` ` ``, `\` and a
/// newline; everything else (including `"`) stays literal. Inside double
/// quotes `\"` is an escape too, so literal quotes and backslashes before
/// them need extra escaping.
fn unquoted_heredoc_to_double_quoted(content: &str) -> String {
    let mut out = String::with_capacity(content.len());
    let chars: Vec<char> = content.chars().collect();
    // Inside `$(...)` the text is shell code with its own quoting.
    let mut substitution_depth = 0usize;
    let mut i = 0usize;
    while i < chars.len() {
        let ch = chars[i];
        if substitution_depth > 0 {
            match ch {
                '(' => substitution_depth += 1,
                ')' => substitution_depth -= 1,
                _ => {}
            }
            out.push(ch);
            i += 1;
            continue;
        }
        match ch {
            '$' if chars.get(i + 1) == Some(&'(') => {
                substitution_depth = 1;
                out.push_str("$(");
                i += 2;
                continue;
            }
            '\\' => match chars.get(i + 1) {
                Some(&next @ ('$' | '`' | '\\' | '\n')) => {
                    out.push('\\');
                    out.push(next);
                    i += 1;
                }
                Some('"') => out.push_str("\\\\"),
                _ => out.push('\\'),
            },
            '"' => out.push_str("\\\""),
            _ => out.push(ch),
        }
        i += 1;
    }
    out
}

/// Finds `<<DELIM` / `<<-DELIM` operators on a line and replaces each with a
/// unique marker. Tracks quoting across lines.
fn scan_heredoc_operators(
    line: &str,
    in_single: &mut bool,
    in_double: &mut bool,
) -> (String, Vec<PendingHeredoc>) {
    let chars: Vec<char> = line.chars().collect();
    let mut out = String::with_capacity(line.len());
    let mut pending = Vec::new();
    let mut arith_depth = 0usize;
    let mut i = 0usize;

    while i < chars.len() {
        let ch = chars[i];
        if *in_single {
            if ch == '\'' {
                *in_single = false;
            }
            out.push(ch);
            i += 1;
            continue;
        }
        if ch == '\\' {
            out.push(ch);
            if let Some(&next) = chars.get(i + 1) {
                out.push(next);
            }
            i += 2;
            continue;
        }
        if ch == '"' {
            *in_double = !*in_double;
        } else if ch == '\'' && !*in_double {
            *in_single = true;
        } else if !*in_double {
            if ch == '#' && (i == 0 || chars[i - 1].is_whitespace()) {
                out.extend(&chars[i..]);
                break;
            }
            if ch == '(' && chars.get(i + 1) == Some(&'(') {
                arith_depth += 1;
            } else if ch == ')' && chars.get(i + 1) == Some(&')') && arith_depth > 0 {
                arith_depth -= 1;
            } else if ch == '<'
                && arith_depth == 0
                && chars.get(i + 1) == Some(&'<')
                && chars.get(i + 2) != Some(&'<')
                && (i == 0 || chars[i - 1] != '<')
                && let Some((heredoc, end)) = parse_heredoc_operator(&chars, i + 2, pending.len())
            {
                out.push_str(&heredoc.marker);
                pending.push(heredoc);
                i = end;
                continue;
            }
        }
        out.push(ch);
        i += 1;
    }

    (out, pending)
}

fn parse_heredoc_operator(
    chars: &[char],
    mut i: usize,
    count: usize,
) -> Option<(PendingHeredoc, usize)> {
    let strip_tabs = chars.get(i) == Some(&'-');
    if strip_tabs {
        i += 1;
    }
    while matches!(chars.get(i), Some(' ' | '\t')) {
        i += 1;
    }

    let mut delimiter = String::new();
    let mut quoted = false;
    while let Some(&ch) = chars.get(i) {
        match ch {
            '\'' | '"' => {
                quoted = true;
                let close = chars[i + 1..].iter().position(|c| *c == ch)? + i + 1;
                delimiter.extend(&chars[i + 1..close]);
                i = close + 1;
            }
            '\\' => {
                quoted = true;
                delimiter.push(*chars.get(i + 1)?);
                i += 2;
            }
            c if c.is_whitespace() || matches!(c, ';' | '|' | '&' | '<' | '>' | '(' | ')') => break,
            c => {
                delimiter.push(c);
                i += 1;
            }
        }
    }

    if delimiter.is_empty() {
        return None;
    }

    Some((
        PendingHeredoc {
            strip_tabs,
            quoted,
            delimiter,
            marker: format!("\u{1}HEREDOC{count}\u{1}"),
        },
        i,
    ))
}

fn lexer_error_to_string(kind: LexerErrorType, pos: PositionInfo, source: &str) -> String {
    let (line, col) = pos.get_pos_by_code(source);
    let name = match kind {
        LexerErrorType::Singleline => "single-line region",
        LexerErrorType::Unclosed => "unclosed region",
    };

    format!("Lexer error ({name}) at {line}:{col}")
}

fn failure_to_string(failure: Failure, source: &str) -> String {
    match failure {
        Failure::Loud(message) => {
            let description = message
                .message
                .clone()
                .unwrap_or_else(|| "Parse error".to_string());

            if let Some(pos) = message.trace.first() {
                let (line, col) = pos.get_pos_by_code(source);
                if let Some(comment) = message.comment.clone() {
                    format!("{description} at {line}:{col} ({comment})")
                } else {
                    format!("{description} at {line}:{col}")
                }
            } else {
                description
            }
        }
        Failure::Quiet(pos) => {
            let (line, col) = pos.get_pos_by_code(source);
            format!("Parse error at {line}:{col}")
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn assert_simple_words(command: &Command, expected: &[&str]) {
        match command {
            Command::Simple(simple) => {
                let expected_words = expected
                    .iter()
                    .map(|word| word.to_string())
                    .collect::<Vec<_>>();
                assert_eq!(simple.words, expected_words);
            }
            _ => panic!("expected simple command, got {command:?}"),
        }
    }

    #[test]
    fn parses_simple_command_with_keyword_as_argument() {
        let program = parse("echo done\n", None).expect("script should parse");
        assert_eq!(program.statements.len(), 1);
        assert_simple_words(&program.statements[0], &["echo", "done"]);
    }

    #[test]
    fn parses_background_statement_separator() {
        let program = parse("echo a & echo b\n", None).expect("script should parse");
        assert_eq!(program.statements.len(), 2);

        match &program.statements[0] {
            Command::Background(inner) => assert_simple_words(inner, &["echo", "a"]),
            _ => panic!(
                "expected background command, got {:?}",
                program.statements[0]
            ),
        }

        assert_simple_words(&program.statements[1], &["echo", "b"]);
    }

    #[test]
    fn gives_pipeline_higher_precedence_than_or() {
        let program = parse("a || b | c\n", None).expect("script should parse");
        assert_eq!(program.statements.len(), 1);

        let Command::Connection(or_connection) = &program.statements[0] else {
            panic!("expected OR connection, got {:?}", program.statements[0]);
        };
        assert_eq!(or_connection.op, Connector::Or);
        assert_simple_words(&or_connection.left, &["a"]);

        let Command::Connection(pipe_connection) = or_connection.right.as_ref() else {
            panic!(
                "expected pipeline on OR right side, got {:?}",
                or_connection.right
            );
        };
        assert_eq!(pipe_connection.op, Connector::Pipe);
        assert_simple_words(&pipe_connection.left, &["b"]);
        assert_simple_words(&pipe_connection.right, &["c"]);
    }
}
