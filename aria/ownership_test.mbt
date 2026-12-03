///|
test "ARIA ownership rejects self references ancestors and competing owners" {
  let doc = @parser.parse(
      "<div id=ancestor><div id=self aria-owns='self ancestor target target'></div></div>" +
      "<div id=second aria-owns=target></div><span id=target>Owned</span>",
    ).document
  let issues = @aria.validate(doc)
    .iter()
    .filter(i => i.rule_id == "ARIA006")
    .collect()
  assert_eq(issues.length(), 4)
  assert_eq(issues[3].node, doc.by_id("second").unwrap())
  assert_true(issues[3].message.contains("another explicit owner"))
}

///|
test "multi-element ownership cycle rejects the closing edge" {
  let doc = @parser.parse(
      "<div id=a aria-owns=b></div><div id=b aria-owns=c></div><div id=c aria-owns=a></div>",
    ).document
  let issues = @aria.validate(doc)
    .iter()
    .filter(i => i.rule_id == "ARIA006")
    .collect()
  assert_eq(issues.length(), 1)
  assert_eq(issues[0].node, doc.by_id("c").unwrap())
  assert_true(issues[0].message.contains("cycle"))
}
