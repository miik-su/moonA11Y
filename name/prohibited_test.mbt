///|
test "naming prohibition applies to the root while references still use text" {
  let doc = @parser.parse(
      "<p id=p aria-label=Override>Text</p><button id=b aria-labelledby=p></button><img id=i alt='' aria-label=Author><div id=n role=presentation>Text</div><button id=f role=none>Focusable</button>",
    ).document
  assert_eq(@name.compute(doc, doc.by_id("p").unwrap()).text, "")
  assert_eq(@name.compute(doc, doc.by_id("b").unwrap()).text, "Override")
  assert_eq(@name.compute(doc, doc.by_id("i").unwrap()).text, "Author")
  assert_eq(@name.compute(doc, doc.by_id("n").unwrap()).text, "")
  assert_eq(@name.compute(doc, doc.by_id("f").unwrap()).text, "Focusable")
}
