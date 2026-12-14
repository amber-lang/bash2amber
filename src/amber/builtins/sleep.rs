use super::int_arg;
use crate::amber::render::context::RenderContext;

pub(crate) fn render(args: &[String], ctx: &RenderContext) -> Option<String> {
    let [seconds] = args else {
        return None;
    };
    // Fractional seconds (`0.5`) are a `Num` literal in Amber.
    let is_decimal = seconds
        .split_once('.')
        .is_some_and(|(whole, fraction)| {
            !whole.is_empty()
                && !fraction.is_empty()
                && whole.chars().all(|c| c.is_ascii_digit())
                && fraction.chars().all(|c| c.is_ascii_digit())
        });
    let value = if is_decimal {
        seconds.clone()
    } else {
        int_arg(seconds, ctx)?
    };
    Some(format!("trust sleep({value})"))
}
