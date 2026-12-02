///|
pub const VERSION : String = "0.1.0"

///|
pub fn json(
  findings : Array[@engine.Finding],
  source~ : String = "",
  recovery_errors~ : Int32 = 0,
) -> Json {
  let mut errors = 0
  let mut warnings = 0
  let mut info = 0
  let items : Array[Json] = []
  for f in findings {
    match f.severity {
      Error => errors += 1
      Warning => warnings += 1
      Info => info += 1
    }
    items.push({
      "rule_id": Json(f.rule_id),
      "severity": Json(f.severity.text()),
      "node": Json(f.node),
      "element": Json(f.element),
      "message": Json(f.message),
      "recommendation": Json(f.recommendation),
      "standard_reference": Json(f.standard_reference),
      "location": Json::null(),
    })
  }
  {
    "schema_version": 1,
    "tool": "MoonA11y",
    "version": Json(VERSION),
    "source": Json(source),
    "recovery_errors": Json(recovery_errors),
    "summary": {
      "total": Json(findings.length()),
      "errors": Json(errors),
      "warnings": Json(warnings),
      "info": Json(info),
    },
    "findings": Json(items),
  }
}

///|
fn printable(value : String) -> String {
  let out = StringBuilder()
  for c in value {
    if c < ' ' || c == '\u{007F}' || (c >= '\u{0080}' && c <= '\u{009F}') {
      out.write_char(' ')
    } else {
      out.write_char(c)
    }
  }
  out.to_string()
}

///|
pub fn text(
  findings : Array[@engine.Finding],
  source~ : String = "",
  recovery_errors~ : Int32 = 0,
) -> String {
  let out = StringBuilder()
  out <+ "MoonA11y \{VERSION} — \{printable(source)}\n"
  out <+
    "\{findings.length()} finding(s), \{recovery_errors} HTML recovery error(s)\n"
  for f in findings {
    out <+
      "\{f.severity.text()} \{f.rule_id} node=\{f.node} <\{printable(f.element)}> \{printable(f.message)}\n"
    out <+
      "  \{printable(f.recommendation)} [\{printable(f.standard_reference)}]\n"
  }
  out.to_string()
}

///|
pub fn fails(
  findings : Array[@engine.Finding],
  threshold~ : @engine.Severity = Error,
) -> Bool {
  findings.iter().any(f => f.severity >= threshold)
}
