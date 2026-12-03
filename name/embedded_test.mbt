///|
test "embedded native textbox and range expose initial values in widget labels" {
  let doc = @parser.parse(
      "<button id=b aria-labelledby='prompt value range'></button>" +
      "<span id=prompt>Repeat</span><input id=value value=5 aria-label=Wrong>" +
      "<span id=range role=slider aria-valuenow=3 aria-valuetext=times></span>" +
      "<label for=c>Say <textarea>hello</textarea><input id=c type=checkbox> aloud</label>",
    ).document
  assert_eq(@name.compute(doc, doc.by_id("b").unwrap()).text, "Repeat 5 times")
  assert_eq(@name.compute(doc, doc.by_id("c").unwrap()).text, "Say hello aloud")
  assert_eq(@name.compute(doc, doc.by_id("value").unwrap()).text, "Wrong")
}
