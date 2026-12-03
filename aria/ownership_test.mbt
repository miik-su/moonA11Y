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

///|
test "active descendant follows owned children and eligible controlled popups" {
  let doc = @parser.parse(
      "<div id=logical role=listbox aria-owns=outside aria-activedescendant=outside></div>" +
      "<div id=outside role=option>Owned</div>" +
      "<input id=combo role=combobox aria-expanded=true aria-controls=popup aria-activedescendant=choice>" +
      "<div id=popup role=listbox><div id=choice role=option>Choice</div></div>" +
      "<div id=wrong role=listbox aria-controls=popup aria-activedescendant=choice><div role=option>Local</div></div>" +
      "<div id=self role=listbox aria-activedescendant=self><div role=option>Local</div></div>",
    ).document
  let nodes = @aria.validate(doc)
    .iter()
    .filter(i => i.rule_id == "ARIA006")
    .map(i => i.node)
    .collect()
  assert_eq(nodes, [doc.by_id("wrong").unwrap(), doc.by_id("self").unwrap()])
}
