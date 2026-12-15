use super::{path_arg, split_flags};
use crate::amber::render::context::RenderContext;

pub(crate) fn render(args: &[String], ctx: &RenderContext) -> Option<String> {
    let (flags, operands) = split_flags(args)?;
    let [source, destination] = operands.as_slice() else {
        return None;
    };
    let force = match flags.as_slice() {
        [] => false,
        ['f'] => true,
        _ => return None,
    };
    let source = path_arg(source, ctx)?;
    let destination = path_arg(destination, ctx)?;
    if force {
        Some(format!("trust cp({source}, {destination}, true)"))
    } else {
        Some(format!("trust cp({source}, {destination})"))
    }
}
