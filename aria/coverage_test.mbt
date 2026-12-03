///|
test "naming attributes rejected only on covered prohibited roles" {
  let doc = @parser.parse(
      "<p aria-label=Wrong>Text</p><div role=none aria-labelledby=x></div><span id=x>Text</span><button aria-label=Save></button>",
    ).document
  let findings = @aria.validate(doc)
    .iter()
    .filter(issue => issue.rule_id == "ARIA004")
    .collect()
  assert_eq(findings.length(), 2)
}

///|
test "ARIA required values distinguish native meters and focusable separators" {
  let cases = [
    ("<div role=meter></div>", 1),
    ("<meter role=meter value=0.5></meter>", 0),
    ("<span role=separator tabindex=-1></span>", 1),
    ("<hr tabindex=0>", 1),
    ("<hr tabindex=0 aria-valuenow=20>", 0),
    ("<hr>", 0),
    ("<hr hidden tabindex=0>", 0),
    ("<div role=spinbutton></div>", 0),
    ("<select role=combobox><option>One</option></select>", 0),
  ]
  for (html, count) in cases {
    let issues = @aria.validate(@parser.parse(html).document)
    assert_eq(issues.iter().filter(i => i.rule_id == "ARIA005").count(), count)
  }
}

///|
test "ARIA token lists and zero rowspan follow their property value domains" {
  let value = fn(key, text) {
    @aria.valid_value(@aria.property(key).unwrap(), text)
  }
  assert_true(value("aria-rowspan", "0"))
  assert_false(value("aria-colspan", "0"))
  assert_true(value("aria-dropeffect", "copy move"))
  assert_false(value("aria-dropeffect", "copy jump"))
  assert_true(value("aria-relevant", "additions text"))
  assert_false(value("aria-relevant", ""))
}
