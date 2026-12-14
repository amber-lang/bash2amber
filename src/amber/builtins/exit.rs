use super::int_arg;
use crate::amber::render::context::RenderContext;

pub(crate) fn render(args: &[String], ctx: &RenderContext) -> Option<String> {
    match args {
        // A bare `exit` uses the status of the last command, which Amber
        // builtins do not track.
        [] => None,
        [code] => Some(format!("exit({})", int_arg(code, ctx)?)),
        _ => None,
    }
}
