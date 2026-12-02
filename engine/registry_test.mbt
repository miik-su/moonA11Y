///|
test "custom rules duplicate IDs filtering and severity overrides" {
  let registry = @engine.Registry::new()
  let rule : @engine.Rule = {
    id: "CUSTOM001",
    title: "custom",
    severity: Warning,
    standard: "project policy",
    recommendation: "fix",
    applicability: "all documents",
    check: _ => [{ node: -1, message: "test", }],
  }
  assert_true(registry.register(rule))
  assert_false(registry.register(rule))
  let doc = @model.Document::new([])
  assert_eq(registry.analyze(doc).length(), 1)
  let cfg = @engine.Config::new()
  cfg.disabled.push("CUSTOM001")
  assert_eq(registry.analyze(doc, config=cfg).length(), 0)
  assert_eq(registry.validate_config(cfg), None)
}
