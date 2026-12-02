///|
#derive(Debug, Eq, Compare)
pub(all) enum Severity {
  Info
  Warning
  Error
}

///|
pub fn Severity::text(self : Severity) -> String {
  match self {
    Info => "info"
    Warning => "warning"
    Error => "error"
  }
}

///|
#derive(Debug, Eq)
pub(all) struct Diagnostic {
  node : Int32
  message : String
}

///|
pub(all) struct Rule {
  id : String
  title : String
  severity : Severity
  standard : String
  recommendation : String
  applicability : String
  check : (@model.Document) -> Array[Diagnostic]
}

///|
#derive(Debug, Eq)
pub(all) struct Finding {
  rule_id : String
  severity : Severity
  node : Int32
  element : String
  message : String
  recommendation : String
  standard_reference : String
}

///|
pub struct Registry {
  priv rules : Array[Rule]
}

///|
pub fn Registry::new() -> Registry {
  { rules: [], }
}

///|
/// Reject duplicate IDs rather than silently replacing a check.
pub fn Registry::register(self : Registry, rule : Rule) -> Bool {
  if rule.id == "" || self.rules.iter().any(r => r.id == rule.id) {
    return false
  }
  self.rules.push(rule)
  true
}

///|
pub fn Registry::rules(self : Registry) -> Array[Rule] {
  self.rules.copy()
}

///|
pub fn Registry::find(self : Registry, id : String) -> Rule? {
  for rule in self.rules {
    if rule.id == id {
      return Some(rule)
    }
  }
  None
}

///|
#derive(Debug)
pub(all) struct Config {
  disabled : Array[String]
  overrides : Map[String, Severity]
  minimum : Severity
}

///|
pub fn Config::new() -> Config {
  { disabled: [], overrides: Map([]), minimum: Info, }
}

///|
pub fn Registry::validate_config(self : Registry, config : Config) -> String? {
  for id in config.disabled {
    if self.find(id) is None {
      return Some("Unknown disabled rule: " + id)
    }
  }
  for id, _ in config.overrides {
    if self.find(id) is None {
      return Some("Unknown severity override: " + id)
    }
  }
  None
}

///|
pub fn Registry::analyze(
  self : Registry,
  doc : @model.Document,
  config~ : Config = Config::new(),
) -> Array[Finding] {
  let out : Array[Finding] = []
  for rule in self.rules {
    if config.disabled.contains(rule.id) {
      continue
    }
    let severity = config.overrides.get(rule.id).unwrap_or(rule.severity)
    if severity < config.minimum {
      continue
    }
    for diagnostic in (rule.check)(doc) {
      let element = doc
        .node(diagnostic.node)
        .map(n => n.tag)
        .unwrap_or("#document")
      out.push({
        rule_id: rule.id,
        severity,
        node: diagnostic.node,
        element,
        message: diagnostic.message,
        recommendation: rule.recommendation,
        standard_reference: rule.standard,
      })
    }
  }
  out.sort_by((a, b) => {
    let order = a.node.compare(b.node)
    if order != 0 {
      order
    } else {
      let order = a.rule_id.compare(b.rule_id)
      if order != 0 {
        order
      } else {
        a.message.compare(b.message)
      }
    }
  })
  out
}
