use super::{path_arg, split_flags};
use crate::amber::render::context::RenderContext;

pub(crate) fn render(args: &[String], ctx: &RenderContext) -> Option<String> {
    let (flags, operands) = split_flags(args)?;
    let ([source, destination], []) = (operands.as_slice(), flags.as_slice()) else {
        return None;
    };
    Some(format!(
        "trust mv({}, {})",
        path_arg(source, ctx)?,
        path_arg(destination, ctx)?
    ))
}
