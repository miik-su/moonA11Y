///|
test "native states satisfy matching roles only and radio is not tristate" {
  let doc = @parser.parse(
      "<input type=text role=checkbox><input type=checkbox role=checkbox><div role=radio aria-checked=mixed></div><div role=switch aria-checked=mixed></div><div role=checkbox aria-checked=mixed></div>",
    ).document
  let issues = @aria.validate(doc)
  assert_eq(issues.iter().filter(i => i.rule_id == "ARIA005").count(), 1)
  assert_eq(issues.iter().filter(i => i.rule_id == "ARIA003").count(), 2)
}
