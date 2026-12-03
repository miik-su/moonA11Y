///|
test "native states satisfy matching roles only and radio is not tristate" {
  let doc = @parser.parse(
      "<input type=text role=checkbox><input type=checkbox role=checkbox><div role=radio aria-checked=mixed></div><div role=switch aria-checked=mixed></div><div role=checkbox aria-checked=mixed></div>",
    ).document
  let issues = @aria.validate(doc)
  assert_eq(issues.iter().filter(i => i.rule_id == "ARIA005").count(), 1)
  assert_eq(issues.iter().filter(i => i.rule_id == "ARIA003").count(), 2)
}

///|
test "explicit ARIA bounds are checked without guessing defaults" {
  let cases = [
    (
      "aria-valuemin=10 aria-valuemax=5",
      Some("aria-valuemin exceeds aria-valuemax"),
    ),
    (
      "aria-valuemin=5 aria-valuenow=4.9",
      Some("aria-valuenow is below aria-valuemin"),
    ),
    (
      "aria-valuemax=5 aria-valuenow=5.1",
      Some("aria-valuenow exceeds aria-valuemax"),
    ),
    ("aria-valuemin=-2 aria-valuemax=-2 aria-valuenow=-2", None),
    ("aria-valuenow=124", None),
    (
      "aria-valuemin=invalid aria-valuenow=5",
      Some("Invalid value for aria-valuemin"),
    ),
  ]
  for (attributes, expected) in cases {
    let doc = @parser.parse("<div role=slider " + attributes + "></div>").document
    let messages = @aria.validate(doc)
      .iter()
      .filter(issue => issue.rule_id == "ARIA003")
      .map(issue => issue.message)
      .collect()
    assert_eq(messages, expected.iter().collect())
  }
}
