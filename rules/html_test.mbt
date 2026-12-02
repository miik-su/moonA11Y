///|
test "HTML rule positives and decorative negative" {
  let r = @rules.registry()
  let doc = @parser.parse(
      "<html><h1>Title</h1><h3>Jump</h3><img><img alt=''><a href=x></a><button></button><input><p id=dup></p><p id=dup></p>",
    ).document
  let findings = r.analyze(doc)
  for
    id in [
      "HTML001", "HTML003", "HTML005", "HTML006", "HTML007", "HTML008", "HTML010",
    ] {
    assert_true(findings.iter().any(f => f.rule_id == id))
  }
  assert_eq(findings.iter().filter(f => f.rule_id == "HTML001").count(), 1)
  let valid = @parser.parse(
      "<html lang=en><h1>Title</h1><img alt=''><a href=x>Home</a><button>Go</button><label for=i>Name</label><input id=i>",
    ).document
  assert_eq(r.analyze(valid).length(), 0)
}
