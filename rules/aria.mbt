///|
pub fn register_aria(registry : @engine.Registry) -> Unit {
  for
    (id, title) in [
      ("ARIA001", "Concrete role"),
      ("ARIA002", "Known property"),
      ("ARIA003", "Property value"),
      ("ARIA004", "Role compatibility"),
      ("ARIA005", "Required properties"),
      ("ARIA006", "ID references"),
      ("ARIA007", "Required context role"),
      ("ARIA008", "Required owned role"),
    ] {
    let _ = registry.register({
      id,
      title,
      severity: @engine.Error,
      standard: "https://www.w3.org/TR/wai-aria-1.2/",
      recommendation: "Correct the indicated role, property, value or ID reference.",
      applicability: "ARIA 1.2 static subset; see docs/limitations.md",
      check: doc => {
        @aria.validate(doc)
        .iter()
        .filter(i => i.rule_id == id)
        .map(i => @engine.Diagnostic::{ node: i.node, message: i.message, })
        .collect()
      },
    })
  }
}

///|
pub fn registry() -> @engine.Registry {
  let r = @engine.Registry::new()
  register_html(r)
  register_aria(r)
  r
}
