///|
test "ARIA metadata values requirements and references" {
  let doc = @parser.parse(
      "<div role=checkbox aria-checked=maybe aria-mistake=x aria-labelledby='absent absent'></div><div role=slider></div><button aria-level=2>Go</button><div role='unknown button'></div>",
    ).document
  let issues = @aria.validate(doc)
  for id in ["ARIA002", "ARIA003", "ARIA004", "ARIA005", "ARIA006"] {
    assert_true(issues.iter().any(i => i.rule_id == id))
  }
  assert_false(issues.iter().any(i => i.rule_id == "ARIA001"))
  assert_false(@aria.valid_value(@aria.property("aria-level").unwrap(), "0"))
  assert_true(
    @aria.valid_value(@aria.property("aria-valuenow").unwrap(), "2.5"),
  )
}
