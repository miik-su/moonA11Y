///|
pub using @engine {
  type Finding,
  type Severity,
  type Config,
  type Registry,
  type Rule,
  type Diagnostic,
}

///|
#derive(Debug)
pub struct Analysis {
  findings : Array[@engine.Finding]
  recovery_errors : Int32
  nodes : Int32
}

///|
pub fn default_registry() -> @engine.Registry {
  let r = @rules.registry()
  @keyboard.register(r)
  r
}

///|
/// Analyze a complete HTML document; fragment input receives implied html/body.
pub fn analyze(
  source : String,
  config~ : @engine.Config = @engine.Config::new(),
) -> Analysis raise @model.InputError {
  let registry = default_registry()
  if registry.validate_config(config) is Some(message) {
    raise @model.InvalidInput(message)
  }
  let parsed = @parser.parse(source)
  {
    findings: registry.analyze(parsed.document, config~),
    recovery_errors: parsed.recovery_errors,
    nodes: parsed.document.length(),
  }
}
