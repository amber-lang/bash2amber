use std::cell::{Cell, RefCell};
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::rc::Rc;

use heraclitus_compiler::prelude::Message;

use super::syntax::{is_reserved_keyword, normalize_identifier};
use super::types::{Inferred, TypeInfo};

/// State shared by all scopes of one rendering pass.
#[derive(Debug, Default)]
pub(crate) struct SharedState {
    /// Functions called from shell code (command literals). Such functions
    /// must exist as Bash functions, so they are rendered as shell code in the
    /// next pass.
    shell_calls: RefCell<BTreeSet<String>>,
    warnings: RefCell<Vec<(String, Option<String>)>>,
    /// Standard library functions used by the output, by module.
    imports: RefCell<BTreeMap<String, BTreeSet<String>>>,
    /// Helper functions the output needs, by name.
    helpers: RefCell<BTreeMap<String, String>>,
    errexit: Cell<bool>,
}

impl SharedState {
    pub(crate) fn shell_calls(&self) -> BTreeSet<String> {
        self.shell_calls.borrow().clone()
    }

    pub(crate) fn imports(&self) -> BTreeMap<String, BTreeSet<String>> {
        self.imports.borrow().clone()
    }

    pub(crate) fn helpers(&self) -> Vec<String> {
        self.helpers.borrow().values().cloned().collect()
    }

    pub(crate) fn show_warnings(&self) {
        for (message, comment) in self.warnings.borrow().iter() {
            let mut warn = Message::new_warn_msg(message);
            if let Some(comment) = comment {
                warn = warn.comment(comment);
            }
            warn.show();
            eprintln!();
        }
    }
}

/// Amber type of a translated Bash variable.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum VarType {
    Int,
    Text,
    IntArray,
    TextArray,
}

impl VarType {
    pub(crate) fn is_array(self) -> bool {
        matches!(self, VarType::IntArray | VarType::TextArray)
    }

    pub(crate) fn element(self) -> VarType {
        match self {
            VarType::IntArray => VarType::Int,
            _ => VarType::Text,
        }
    }

    pub(crate) fn amber_name(self) -> &'static str {
        match self {
            VarType::Int => "Int",
            VarType::Text => "Text",
            VarType::IntArray => "[Int]",
            VarType::TextArray => "[Text]",
        }
    }

    /// Value used when a variable has to be declared before Bash assigns it.
    pub(crate) fn default_value(self) -> &'static str {
        match self {
            VarType::Int => "0",
            VarType::Text => "\"\"",
            VarType::IntArray => "[Int]",
            VarType::TextArray => "[Text]",
        }
    }
}

#[derive(Debug, Clone)]
pub(super) struct TypeCommentParam {
    /// `None` for unnamed params like `(Text)`, `Some(name)` for `(name: Text)`.
    pub(super) name: Option<String>,
    pub(super) type_name: String,
}

#[derive(Debug, Clone)]
pub(super) struct TypeCommentSignature {
    pub(super) params: Vec<TypeCommentParam>,
    pub(super) return_contract: TypeCommentReturnContract,
}

#[derive(Debug, Clone)]
pub(super) enum TypeCommentReturnContract {
    Null,
    TypedVariable {
        type_name: String,
        variable_name: String,
    },
}

#[derive(Debug, Clone)]
pub(super) enum FunctionTypeHint {
    Missing,
    Invalid,
    Typed(TypeCommentSignature),
}

#[derive(Debug, Clone)]
pub(super) struct FunctionHint {
    pub(super) function_line: usize,
    pub(super) type_hint: FunctionTypeHint,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum FunctionRenderMode {
    /// Function body and call sites render as native Amber
    Native,
    /// Function body may contain trust $ for unsupported statements, but call sites render natively.
    /// Used for variadic functions ($@, $*) or functions with minor unsupported patterns.
    ShallowFallback,
    /// Both function definition and call sites fall back to trust $ literals.
    /// Used when function captures self-call return value or has conflicting types.
    FullFallback,
}

#[derive(Debug, Clone)]
pub(super) struct FunctionSig {
    pub(super) amber_name: String,
    pub(super) arity: usize,
    pub(super) returns_value: bool,
    pub(super) render_mode: FunctionRenderMode,
    pub(super) typed_signature: Option<TypeCommentSignature>,
    pub(super) global_vars: Vec<(String, VarType)>,
    /// Amber types of the parameters (one per positional argument).
    pub(super) param_types: Vec<VarType>,
    /// Set when the function returns the text it would print (its output is
    /// produced by `echo` statements in tail position only).
    pub(super) echo_return: Option<VarType>,
    /// The function returns a non-zero status (`return 1`): it becomes a
    /// failable Amber function (`fail 1`).
    pub(super) failable: bool,
    /// The exit status of the function is fully determined by explicit
    /// `return` statements (its last statement cannot fail).
    pub(super) status_known: bool,
}

#[derive(Debug, Clone)]
pub(crate) struct RenderContext {
    var_aliases: HashMap<String, String>,
    declared_vars: HashSet<String>,
    functions: HashMap<String, FunctionSig>,
    positional_scopes: Vec<HashMap<usize, String>>,
    function_hints: HashMap<String, Vec<FunctionHint>>,
    function_hint_cursors: HashMap<String, usize>,
    return_var_stack: Vec<String>,
    source_path: Option<String>,
    var_types: HashMap<String, VarType>,
    split_safe_aliases: HashSet<String>,
    type_info: Rc<TypeInfo>,
    echo_return: Option<VarType>,
    /// Inside a function: whether it is failable.
    function_failable: Option<bool>,
    /// Name of the Amber function being rendered.
    current_function: Option<String>,
    /// True when the previous Bash command certainly succeeded but was
    /// rendered without updating Amber's `status()`.
    status_zero: bool,
    /// Variables referenced after the command currently being rendered, in
    /// any enclosing block.
    outer_refs: Rc<HashSet<String>>,
    forced_shell_functions: Rc<HashSet<String>>,
    shared: Rc<SharedState>,
}

impl RenderContext {
    pub(super) fn new(
        function_hints: HashMap<String, Vec<FunctionHint>>,
        source_path: Option<String>,
        type_info: Rc<TypeInfo>,
        forced_shell_functions: Rc<HashSet<String>>,
        shared: Rc<SharedState>,
    ) -> Self {
        Self {
            var_aliases: HashMap::new(),
            declared_vars: HashSet::new(),
            functions: HashMap::new(),
            positional_scopes: Vec::new(),
            function_hints,
            function_hint_cursors: HashMap::new(),
            return_var_stack: Vec::new(),
            source_path,
            var_types: HashMap::new(),
            split_safe_aliases: HashSet::new(),
            type_info,
            echo_return: None,
            function_failable: None,
            current_function: None,
            status_zero: false,
            outer_refs: Rc::new(HashSet::new()),
            forced_shell_functions,
            shared,
        }
    }

    /// Inferred Amber type of a raw Bash variable, or `None` when the variable
    /// cannot be represented in Amber and must stay a shell variable.
    pub(super) fn inferred_type(&self, raw: &str) -> Option<VarType> {
        match self.type_info.var(raw) {
            Some(Inferred::Known(ty)) => Some(ty),
            Some(Inferred::Conflict) => None,
            None => Some(VarType::Text),
        }
    }

    pub(super) fn type_info(&self) -> &TypeInfo {
        &self.type_info
    }

    /// Type of an already declared Amber variable.
    pub(super) fn alias_type(&self, alias: &str) -> VarType {
        self.var_types.get(alias).copied().unwrap_or(VarType::Text)
    }

    /// True when an unquoted expansion of the variable is not affected by
    /// word splitting or globbing.
    pub(super) fn is_split_safe(&self, alias: &str) -> bool {
        self.alias_type(alias) == VarType::Int || self.split_safe_aliases.contains(alias)
    }

    fn record_split_safety(&mut self, raw: &str, alias: &str) {
        if self.type_info.is_split_safe(raw) {
            self.split_safe_aliases.insert(alias.to_string());
        } else {
            self.split_safe_aliases.remove(alias);
        }
    }

    /// Type of a raw Bash variable that is currently visible in Amber.
    pub(super) fn var_type(&self, raw: &str) -> Option<VarType> {
        self.resolve_var(raw).map(|alias| self.alias_type(&alias))
    }

    /// Return type of the enclosing function when it returns its output.
    pub(super) fn echo_return(&self) -> Option<VarType> {
        self.echo_return
    }

    pub(super) fn set_echo_return(&mut self, ty: Option<VarType>) {
        self.echo_return = ty;
    }

    /// `Some(failable)` inside a function body, `None` at the top level.
    pub(super) fn function_failable(&self) -> Option<bool> {
        self.function_failable
    }

    /// Amber expression for Bash's `$?` before the current command.
    pub(super) fn status_expr(&self) -> &'static str {
        if self.status_zero { "0" } else { "status()" }
    }

    pub(super) fn set_status_zero(&mut self, zero: bool) {
        self.status_zero = zero;
    }

    pub(super) fn current_function(&self) -> Option<&str> {
        self.current_function.as_deref()
    }

    pub(super) fn set_current_function(&mut self, name: Option<String>) {
        self.current_function = name;
    }

    pub(super) fn set_function_failable(&mut self, failable: Option<bool>) {
        self.function_failable = failable;
    }

    /// `set -e` is active: failing commands end the script.
    pub(super) fn errexit(&self) -> bool {
        self.shared.errexit.get()
    }

    pub(super) fn set_errexit(&self, enabled: bool) {
        self.shared.errexit.set(enabled);
    }

    /// Wraps a failable statement: ignore failures, or exit with the status
    /// of the failed command when `set -e` is active.
    pub(super) fn handle_failure(&self, statement: &str) -> String {
        if self.errexit() {
            format!("{statement} failed(code) {{ exit(code) }}")
        } else {
            format!("trust {statement}")
        }
    }

    pub(super) fn outer_refs(&self) -> Rc<HashSet<String>> {
        Rc::clone(&self.outer_refs)
    }

    pub(super) fn set_outer_refs(&mut self, refs: Rc<HashSet<String>>) {
        self.outer_refs = refs;
    }

    pub(super) fn declare_var(&mut self, raw: &str) -> String {
        let ty = self.inferred_type(raw).unwrap_or(VarType::Text);
        self.declare_var_typed(raw, ty)
    }

    pub(super) fn declare_var_typed(&mut self, raw: &str, ty: VarType) -> String {
        if let Some(existing) = self.var_aliases.get(raw).cloned() {
            self.declared_vars.insert(existing.clone());
            self.var_types.insert(existing.clone(), ty);
            self.record_split_safety(raw, &existing);
            return existing;
        }

        let candidate = self.next_unique_var_name(raw);
        self.var_aliases.insert(raw.to_string(), candidate.clone());
        self.declared_vars.insert(candidate.clone());
        self.var_types.insert(candidate.clone(), ty);
        self.record_split_safety(raw, &candidate);
        candidate
    }

    pub(super) fn declare_local_var(&mut self, raw: &str) -> String {
        let ty = self.inferred_type(raw).unwrap_or(VarType::Text);
        let candidate = self.next_unique_var_name(raw);
        self.var_aliases.insert(raw.to_string(), candidate.clone());
        self.declared_vars.insert(candidate.clone());
        self.var_types.insert(candidate.clone(), ty);
        self.record_split_safety(raw, &candidate);
        candidate
    }

    fn next_unique_var_name(&self, raw: &str) -> String {
        let mut candidate = normalize_identifier(raw);
        if is_reserved_keyword(&candidate) {
            candidate.push_str("_var");
        }

        let base = candidate.clone();
        let mut index = 2usize;
        while self.declared_vars.contains(&candidate)
            || self.var_aliases.values().any(|name| name == &candidate)
            || self
                .functions
                .values()
                .any(|sig| sig.amber_name == candidate)
        {
            candidate = format!("{base}_{index}");
            index += 1;
        }
        candidate
    }

    pub(super) fn resolve_var(&self, raw: &str) -> Option<String> {
        let alias = self.var_aliases.get(raw)?;
        self.declared_vars
            .contains(alias)
            .then(|| alias.to_string())
    }

    pub(super) fn bind_var_alias(&mut self, raw: &str, alias: &str) {
        self.var_aliases.insert(raw.to_string(), alias.to_string());
        self.declared_vars.insert(alias.to_string());
    }

    pub(super) fn set_alias_type(&mut self, alias: &str, ty: VarType) {
        self.var_types.insert(alias.to_string(), ty);
    }

    pub(super) fn with_child_scope(&self) -> Self {
        Self {
            var_aliases: self.var_aliases.clone(),
            declared_vars: self.declared_vars.clone(),
            functions: self.functions.clone(),
            positional_scopes: self.positional_scopes.clone(),
            function_hints: self.function_hints.clone(),
            function_hint_cursors: self.function_hint_cursors.clone(),
            return_var_stack: self.return_var_stack.clone(),
            source_path: self.source_path.clone(),
            var_types: self.var_types.clone(),
            split_safe_aliases: self.split_safe_aliases.clone(),
            type_info: Rc::clone(&self.type_info),
            echo_return: self.echo_return,
            function_failable: self.function_failable,
            current_function: self.current_function.clone(),
            status_zero: false,
            outer_refs: Rc::clone(&self.outer_refs),
            forced_shell_functions: Rc::clone(&self.forced_shell_functions),
            shared: Rc::clone(&self.shared),
        }
    }

    pub(super) fn merge_from_child(&mut self, child: Self) {
        self.functions.extend(child.functions);

        for (name, child_cursor) in child.function_hint_cursors {
            let cursor = self.function_hint_cursors.entry(name).or_insert(0);
            *cursor = (*cursor).max(child_cursor);
        }
    }

    pub(super) fn register_function(&mut self, raw: &str, sig: FunctionSig) {
        self.functions.insert(raw.to_string(), sig);
    }

    pub(super) fn resolve_function(&self, raw: &str) -> Option<&FunctionSig> {
        // Quoting the command name (`"name" args`) still calls the function.
        let unquoted = raw
            .strip_prefix('"')
            .and_then(|s| s.strip_suffix('"'))
            .or_else(|| raw.strip_prefix('\'').and_then(|s| s.strip_suffix('\'')))
            .unwrap_or(raw);
        self.functions.get(unquoted)
    }

    pub(super) fn next_function_hint(&mut self, raw: &str) -> Option<FunctionHint> {
        let hints = self.function_hints.get(raw)?;
        let cursor = self
            .function_hint_cursors
            .entry(raw.to_string())
            .or_insert(0);
        let hint = hints.get(*cursor).cloned();
        *cursor += 1;
        hint
    }

    pub(super) fn warn(&self, message: &str, comment: Option<&str>) {
        let rendered = if let Some(path) = &self.source_path {
            format!("{message} ({path})")
        } else {
            message.to_string()
        };
        self.shared
            .warnings
            .borrow_mut()
            .push((rendered, comment.map(ToOwned::to_owned)));
    }

    /// Imports a function from the Amber standard library.
    pub(super) fn import(&self, module: &str, name: &str) {
        self.shared
            .imports
            .borrow_mut()
            .entry(module.to_string())
            .or_default()
            .insert(name.to_string());
    }

    /// Adds a helper function definition to the output.
    pub(super) fn use_helper(&self, name: &str, source: &str) {
        self.shared
            .helpers
            .borrow_mut()
            .insert(name.to_string(), source.to_string());
    }

    /// True when the function has to be defined as a Bash function.
    pub(super) fn is_forced_shell_function(&self, raw: &str) -> bool {
        self.forced_shell_functions.contains(raw)
    }

    /// Records that shell code calls the function.
    pub(super) fn record_shell_call(&self, raw: &str) {
        let unquoted = raw.trim_matches(|c| c == '"' || c == '\'');
        if let Some(sig) = self.functions.get(unquoted)
            && sig.render_mode != FunctionRenderMode::FullFallback
        {
            self.shared
                .shell_calls
                .borrow_mut()
                .insert(unquoted.to_string());
        }
    }

    pub(super) fn push_positional_scope_with_names(&mut self, names: &[String]) {
        let mut map = HashMap::new();
        for (index, name) in names.iter().enumerate() {
            map.insert(index + 1, name.clone());
        }
        self.positional_scopes.push(map);
    }

    pub(super) fn push_return_var(&mut self, name: &str) {
        self.return_var_stack.push(name.to_string());
    }

    pub(super) fn current_return_var(&self) -> Option<&str> {
        self.return_var_stack.last().map(String::as_str)
    }

    pub(super) fn resolve_positional(&self, index: usize) -> Option<String> {
        self.positional_scopes
            .iter()
            .rev()
            .find_map(|scope| scope.get(&index).cloned())
    }
}
