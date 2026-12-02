///|
test "depth node limits and returned collection isolation" {
  let nodes : Array[@model.Node] = []
  for i in 0..<130 {
    nodes.push({
      tag: "div",
      text: "",
      attributes: Map([]),
      parent: if i == 0 {
        None
      } else {
        Some(i - 1)
      },
    })
  }
  assert_true(
    try {
      let _ = @model.Document::new(nodes)
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      let _ = @model.Document::new(nodes, max_nodes=5)
      false
    } catch {
      _ => true
    },
  )
  let doc = @model.Document::new([
    { tag: "div", text: "", attributes: { "id": "x" }, parent: None, },
    { tag: "", text: "child", attributes: Map([]), parent: Some(0), },
  ])
  doc.children(0).clear()
  doc.node(0).unwrap().attributes["id"] = "changed"
  assert_eq(doc.children(0), [1])
  assert_eq(doc.attr(0, "id"), Some("x"))
}
