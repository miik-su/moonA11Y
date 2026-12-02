///|
test "report roundtrip summary escaping and threshold" {
  let f : @engine.Finding = {
    rule_id: "X",
    severity: Warning,
    node: 1,
    element: "img",
    message: "quote\"\n\u{001B}恶意",
    recommendation: "fix",
    standard_reference: "policy",
  }
  let encoded = @report.json([f], source="a\".html").stringify()
  let decoded = @json.parse(encoded)
  assert_eq(decoded, @report.json([f], source="a\".html"))
  assert_false(@report.text([f]).contains("\u{001B}"))
  assert_false(@report.fails([f]))
  assert_true(@report.fails([f], threshold=Warning))
}
