///|
test "built-in rules use HTML name fallbacks and reject prohibited ARIA labels" {
  let doc = @parser.parse(
      "<!doctype html><html lang=en><h1>Checks</h1>" +
      "<map name=m><area href=/ alt=Navigation></map>" +
      "<button aria-labelledby=empty aria-label=Save></button><span id=empty></span>" +
      "<p id=wrong aria-label=Prohibited>Text</p><hr id=splitter tabindex=0>",
    ).document
  let findings = @rules.registry().analyze(doc)
  assert_false(
    findings.iter().any(f => f.rule_id == "HTML005" || f.rule_id == "HTML006"),
  )
  assert_true(
    findings
    .iter()
    .any(f => f.rule_id == "ARIA004" && Some(f.node) == doc.by_id("wrong")),
  )
  assert_true(
    findings
    .iter()
    .any(f => f.rule_id == "ARIA005" && Some(f.node) == doc.by_id("splitter")),
  )
}
