///|
test "html recovery entities and limits" {
  let parsed = @parser.parse("<title>T</title><p id=x>A &amp; B<img alt='x'>")
  let doc = parsed.document
  let p = doc.by_id("x").unwrap()
  assert_eq(doc.node(p).unwrap().tag, "p")
  assert_eq(doc.node(doc.children(p)[0]).unwrap().text, "A & B")
  let limited = try {
    let _ = @parser.parse("<p>long", max_units=2)
    false
  } catch {
    _ => true
  }
  assert_true(limited)
}
