///|
test "malformed Unicode raw text and adaptation limits" {
  for
    html in [
      "", "<", "<!--", "<input x='", "<p>😀中文&amp;\u{0000}", "<script><button></script><button>Go",
      "<table><div>foster</div><tr><td>x",
    ] {
    let parsed = @parser.parse(html)
    assert_true(parsed.document.length() > 0)
  }
  assert_true(
    try {
      let _ = @parser.parse("<div><div><div></div></div></div>", max_depth=2)
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      let _ = @parser.parse("<p>A</p><p>B</p>", max_nodes=2)
      false
    } catch {
      _ => true
    },
  )
}
