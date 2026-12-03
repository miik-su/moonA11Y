///|
test "embedded native selects use initial selectedness and option text" {
  let cases = [
    (
      "<select id=s><optgroup disabled><option>Skip</option></optgroup><option disabled>Skip</option><option label='Shown' value=raw>Fallback</option></select>",
      "Shown",
    ),
    (
      "<select id=s><option selected>Earlier</option><option selected value=raw>Later</option></select>",
      "Later",
    ),
    (
      "<select id=s multiple><option selected>One</option><option>Skip</option><option selected>Two</option></select>",
      "One Two",
    ),
    ("<select id=s size=3><option>Skip</option></select>", ""),
    ("<select id=s multiple><option>Skip</option></select>", ""),
    (
      "<select id=s><option disabled selected>Chosen</option><option>Other</option></select>",
      "Chosen",
    ),
  ]
  for (markup, value) in cases {
    let doc = @parser.parse(
        "<button id=b aria-labelledby='prefix s'></button><span id=prefix>Choose</span>" +
        markup,
      ).document
    assert_eq(
      @name.compute(doc, doc.by_id("b").unwrap()).text,
      @model.normalize("Choose " + value),
    )
  }
}

///|
test "embedded ARIA listbox uses selected options and logical ownership" {
  let doc = @parser.parse(
      "<button id=b aria-labelledby='prompt list'></button><span id=prompt>Send to</span>" +
      "<div id=list role=listbox aria-label=Recipients aria-multiselectable=true aria-activedescendant=active aria-owns='external picked'>" +
      "<div role=group><div id=picked role=option aria-selected=true aria-label=Alice>Other text</div></div>" +
      "<div id=active role=option>Focused only</div><div role=option aria-selected=true hidden>Hidden</div></div>" +
      "<div id=external role=option aria-selected=true>Bob</div>",
    ).document
  assert_eq(
    @name.compute(doc, doc.by_id("b").unwrap()).text,
    "Send to Bob Alice",
  )
  assert_eq(@name.compute(doc, doc.by_id("list").unwrap()).text, "Recipients")
}
