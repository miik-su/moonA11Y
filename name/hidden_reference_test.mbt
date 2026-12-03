///|
test "hidden descendants follow the visibility of each reference root" {
  let doc = @parser.parse(
      "<button id=target aria-labelledby='visible hidden' aria-describedby=visible></button>" +
      "<span id=visible>Visible <span hidden>omit</span></span>" +
      "<span id=hidden hidden>Hidden <span hidden>include</span></span>",
    ).document
  let target = doc.by_id("target").unwrap()
  assert_eq(@name.compute(doc, target).text, "Visible Hidden include")
  assert_eq(@name.description(doc, target).text, "Visible")
}

///|
test "directly associated hidden label supplies a name" {
  let doc = @parser.parse(
      "<label hidden for=i>Hidden label</label><input id=i>",
    ).document
  assert_eq(@name.compute(doc, doc.by_id("i").unwrap()).text, "Hidden label")
}
