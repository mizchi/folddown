///| Normalize canonical Markdown through mizchi/markdown.

///|
/// This is the first boundary of the Folddown pipeline. Reader-specific
/// selection is intentionally added after the Markdown integration is stable.
pub fn normalize_markdown(source : String) -> String {
  @markdown.md_parse_and_render(source)
}
