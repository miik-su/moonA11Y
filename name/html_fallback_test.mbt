///|
test "HTML name fallbacks preserve source and precedence" {
  let cases = [
    ("<map name=m><area id=t href=/ alt=Map title=Wrong></map>", "Map", "alt"),
    (
      "<label for=t>Label</label><input id=t type=IMAGE alt=Wrong>", "Label", "label",
    ),
    ("<input id=t type=IMAGE alt=Picture title=Wrong>", "Picture", "alt"),
    ("<input id=t type=image alt='' title=Send>", "Send", "title"),
    ("<input id=t type=image>", "Submit", "default"),
    ("<input id=t type=button value='' title=Run>", "Run", "title"),
    ("<input id=t title=Name placeholder=Wrong>", "Name", "title"),
    (
      "<textarea id=t placeholder=Hint aria-placeholder=Wrong></textarea>", "Hint",
      "placeholder",
    ),
    (
      "<input id=t placeholder=' ' aria-placeholder=Hint>", "Hint", "aria-placeholder",
    ),
    (
      "<table id=t title=Wrong><caption>Results</caption><tr><td>Row</td></tr></table>",
      "Results", "caption",
    ),
    (
      "<fieldset id=t title=Group><legend></legend></fieldset>", "Group", "title",
    ),
  ]
  for (html, expected, source) in cases {
    let doc = @parser.parse(html).document
    let result = @name.compute(doc, doc.by_id("t").unwrap())
    assert_eq(result.text, expected)
    assert_eq(result.source, source)
  }
}
