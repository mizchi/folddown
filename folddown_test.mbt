///| The initial integration contract: Folddown delegates canonical Markdown

///|
/// normalization to mizchi/markdown and preserves readable Markdown output.
test "normalize_markdown uses the Markdown integration" {
  let source = "# Folddown\n\nA **canonical** document.\n"

  assert_eq(
    @folddown.normalize_markdown(source),
    "# Folddown\n\nA **canonical** document.\n",
  )
}
