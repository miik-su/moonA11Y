///|
test "model guards and ownership" {
  let attrs = { "ID": "a" }
  let doc = @model.Document::new([
    { tag: "DIV", attributes: attrs, text: "", parent: None, },
  ])
  attrs["ID"] = "changed"
  assert_eq(doc.attr(0, "id"), Some("a"))
  assert_eq(doc.by_id("a"), Some(0))
  assert_eq(doc.node(-1), None)
  assert_eq(@model.normalize(" a\n b\t"), "a b")
  let rejected = try {
    let _ = @model.Document::new([
      { tag: "div", attributes: {}, text: "", parent: Some(0), },
    ])
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
