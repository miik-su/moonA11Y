///|
pub fn check(doc : @model.Document, id : String) -> Array[@engine.Diagnostic] {
  let out : Array[@engine.Diagnostic] = []
  for i in 0..<doc.length() {
    let n = doc.node(i).unwrap()
    if n.tag == "" || doc.hidden(i) || n.attributes.contains("disabled") {
      continue
    }
    let tab = doc
      .attr(i, "tabindex")
      .bind(v => Some(@string.parse_int(v)) catch { _ => None })
    let native = @semantic.native_focusable(doc, i)
    let role = @semantic.role(doc, i).unwrap_or("")
    let message = match id {
      "KEY001" =>
        if tab is Some(v) && v > 0 {
          "Positive tabindex changes sequential focus order"
        } else {
          ""
        }
      "KEY002" =>
        if @semantic.interactive_role(role) &&
          !native &&
          tab is None &&
          !(n.tag == "option" && role == "option") {
          "Custom widget has no static focus mechanism; review keyboard implementation"
        } else {
          ""
        }
      "KEY003" =>
        if tab is Some(v) &&
          v >= 0 &&
          (role == "none" || role == "presentation") {
          "Focusable element has presentational role"
        } else {
          ""
        }
      "KEY004" =>
        if doc.attr(i, "tabindex") is Some(_) && tab is None {
          "Invalid tabindex integer"
        } else {
          ""
        }
      "KEY005" =>
        if tab is Some(v) &&
          v >= 0 &&
          !native &&
          !@semantic.interactive_role(role) {
          "Focusable noninteractive element; review whether focus is intentional"
        } else {
          ""
        }
      _ => ""
    }
    if message != "" {
      out.push({ node: i, message, })
    }
  }
  out
}

///|
pub fn register(registry : @engine.Registry) -> Unit {
  for id in ["KEY001", "KEY002", "KEY003", "KEY004", "KEY005"] {
    let _ = registry.register({
      id,
      title: "Static keyboard review",
      severity: @engine.Warning,
      standard: "https://www.w3.org/TR/WCAG22/#keyboard-accessible",
      recommendation: "Verify keyboard operation and focus behavior in a browser.",
      applicability: "Static hints; event handlers and runtime focus are not evaluated",
      check: doc => check(doc, id),
    })
  }
}
