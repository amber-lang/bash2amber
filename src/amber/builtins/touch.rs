use super::path_arg;
use crate::amber::render::context::RenderContext;

pub(crate) fn render(args: &[String], ctx: &RenderContext) -> Option<String> {
    let [path] = args else {
        return None;
    };
    if path.starts_with('-') {
        return None;
    }
    Some(format!("trust touch({})", path_arg(path, ctx)?))
}
