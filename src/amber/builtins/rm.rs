use super::{path_arg, split_flags};
use crate::amber::render::context::RenderContext;

/// `rm [-r] [-f] path` → `rm(path, recursive, force)`.
pub(crate) fn render(args: &[String], ctx: &RenderContext) -> Option<String> {
    let (flags, operands) = split_flags(args)?;
    let [path] = operands.as_slice() else {
        return None;
    };
    let mut recursive = false;
    let mut force = false;
    for flag in flags {
        match flag {
            'r' | 'R' => recursive = true,
            'f' => force = true,
            _ => return None,
        }
    }

    let path = path_arg(path, ctx)?;
    let call = match (recursive, force) {
        (false, false) => format!("rm({path})"),
        (true, false) => format!("rm({path}, true)"),
        (recursive, true) => format!("rm({path}, {recursive}, true)"),
    };
    Some(format!("trust {call}"))
}
