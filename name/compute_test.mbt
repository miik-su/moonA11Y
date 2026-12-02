///|
test "name priority hidden references self cycles labels and descriptions" {
  let doc = @parser.parse(
      "<button id=b aria-labelledby='x y' aria-label=ignored title=help></button><span id=x hidden>First</span><span id=y>Second</span><label for=i>Account</label><input id=i><button id=s aria-labelledby=s aria-label=Self></button><button id=c aria-labelledby=d></button><span id=d aria-labelledby=c>Cycle text</span>",
    ).document
  assert_eq(@name.compute(doc, doc.by_id("b").unwrap()).text, "First Second")
  assert_eq(@name.description(doc, doc.by_id("b").unwrap()).text, "help")
  assert_eq(@name.compute(doc, doc.by_id("i").unwrap()).text, "Account")
  assert_eq(@name.compute(doc, doc.by_id("s").unwrap()).text, "Self")
  assert_eq(@name.compute(doc, doc.by_id("c").unwrap()).text, "Cycle text")
}

///|
test "hidden content decorative alt and title fallback" {
  let doc = @parser.parse(
      "<button id=b>Save<span hidden>secret</span><img alt=' icon'></button><img id=d alt='' title=decorative><a id=t href=x title=Help></a>",
    ).document
  assert_eq(@name.compute(doc, doc.by_id("b").unwrap()).text, "Save icon")
  assert_eq(@name.compute(doc, doc.by_id("d").unwrap()).text, "")
  assert_eq(@name.compute(doc, doc.by_id("t").unwrap()).text, "Help")
  assert_eq(@name.description(doc, doc.by_id("t").unwrap()).text, "")
}
