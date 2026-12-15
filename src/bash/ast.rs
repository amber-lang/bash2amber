#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Program {
    pub statements: Vec<Command>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Command {
    Simple(SimpleCommand),
    Background(Box<Command>),
    Connection(Connection),
    Arithmetic(ArithmeticCommand),
    If(IfCommand),
    While(WhileCommand),
    For(ForCommand),
    CStyleFor(CStyleForCommand),
    Case(CaseCommand),
    Function(FunctionDef),
    Group(Vec<Command>),
    Subshell(Vec<Command>),
    /// A compound command followed by redirections (`done < file`).
    Redirect(Box<Command>, Vec<String>),
    /// `! cmd` for compound commands (`! (( x < 3 ))`, `! { ...; }`).
    Not(Box<Command>),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SimpleCommand {
    pub words: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Connection {
    pub left: Box<Command>,
    pub op: Connector,
    pub right: Box<Command>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ArithmeticCommand {
    pub expression: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Connector {
    Pipe,
    And,
    Or,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct IfCommand {
    pub condition: Box<Command>,
    pub then_body: Vec<Command>,
    pub else_body: Option<Vec<Command>>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct WhileCommand {
    /// `until` loops run while the condition fails.
    pub until: bool,
    pub condition: Box<Command>,
    pub body: Vec<Command>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ForCommand {
    /// `select name in ...` (an interactive menu loop) instead of `for`.
    pub select: bool,
    pub variable: String,
    pub items: Vec<String>,
    pub body: Vec<Command>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CStyleForCommand {
    pub init: String,
    pub condition: String,
    pub update: String,
    pub body: Vec<Command>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CaseCommand {
    pub word: String,
    pub clauses: Vec<CaseClause>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CaseClause {
    pub patterns: Vec<String>,
    pub body: Vec<Command>,
    pub terminator: CaseClauseTerminator,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CaseClauseTerminator {
    Break,
    Fallthrough,
    TestNext,
    End,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FunctionDef {
    pub name: String,
    pub body: Vec<Command>,
}

impl Command {
    /// Direct sub-commands: conditions and bodies of compound commands.
    pub fn children(&self) -> Vec<&Command> {
        match self {
            Command::Simple(_) | Command::Arithmetic(_) => Vec::new(),
            Command::Background(inner) | Command::Redirect(inner, _) | Command::Not(inner) => {
                vec![inner.as_ref()]
            }
            Command::Connection(connection) => {
                vec![connection.left.as_ref(), connection.right.as_ref()]
            }
            Command::If(if_cmd) => std::iter::once(if_cmd.condition.as_ref())
                .chain(&if_cmd.then_body)
                .chain(if_cmd.else_body.iter().flatten())
                .collect(),
            Command::While(while_cmd) => std::iter::once(while_cmd.condition.as_ref())
                .chain(&while_cmd.body)
                .collect(),
            Command::For(for_cmd) => for_cmd.body.iter().collect(),
            Command::CStyleFor(for_cmd) => for_cmd.body.iter().collect(),
            Command::Case(case_cmd) => case_cmd
                .clauses
                .iter()
                .flat_map(|clause| &clause.body)
                .collect(),
            Command::Function(function) => function.body.iter().collect(),
            Command::Group(body) | Command::Subshell(body) => body.iter().collect(),
        }
    }

    /// Command lists nested directly in this command (bodies of compound
    /// commands, not conditions).
    pub fn bodies_mut(&mut self) -> Vec<&mut Vec<Command>> {
        match self {
            Command::Simple(_) | Command::Arithmetic(_) | Command::Connection(_) => Vec::new(),
            Command::Background(inner) | Command::Redirect(inner, _) | Command::Not(inner) => {
                inner.bodies_mut()
            }
            Command::If(if_cmd) => std::iter::once(&mut if_cmd.then_body)
                .chain(if_cmd.else_body.as_mut())
                .collect(),
            Command::While(while_cmd) => vec![&mut while_cmd.body],
            Command::For(for_cmd) => vec![&mut for_cmd.body],
            Command::CStyleFor(for_cmd) => vec![&mut for_cmd.body],
            Command::Case(case_cmd) => case_cmd
                .clauses
                .iter_mut()
                .map(|clause| &mut clause.body)
                .collect(),
            Command::Function(function) => vec![&mut function.body],
            Command::Group(body) | Command::Subshell(body) => vec![body],
        }
    }

    /// Words that appear directly in this command (not in sub-commands).
    pub fn own_words(&self) -> Vec<&str> {
        match self {
            Command::Simple(simple) => simple.words.iter().map(String::as_str).collect(),
            Command::Arithmetic(arith) => vec![arith.expression.as_str()],
            Command::Redirect(_, redirections) => redirections.iter().map(String::as_str).collect(),
            Command::For(for_cmd) => for_cmd.items.iter().map(String::as_str).collect(),
            Command::CStyleFor(for_cmd) => vec![
                for_cmd.init.as_str(),
                for_cmd.condition.as_str(),
                for_cmd.update.as_str(),
            ],
            Command::Case(case_cmd) => std::iter::once(case_cmd.word.as_str())
                .chain(
                    case_cmd
                        .clauses
                        .iter()
                        .flat_map(|clause| clause.patterns.iter().map(String::as_str)),
                )
                .collect(),
            _ => Vec::new(),
        }
    }

    /// Visits this command and all nested commands (including function bodies).
    pub fn walk(&self, visit: &mut dyn FnMut(&Command)) {
        visit(self);
        for child in self.children() {
            child.walk(visit);
        }
    }
}
