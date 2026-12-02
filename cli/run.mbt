///|
pub const HELP : String =
  #|moon-a11y check FILE... [--format text|json] [--severity info|warning|error]
  #|                      [--disable RULE] [--output PATH]
  #|moon-a11y rules | version | help
  #|moon-a11y contrast COLOR COLOR
  #|Exit: 0 success, 1 findings/contrast failure, 2 arguments, 3 input/output failure

///|
/// IO is injected so CLI behavior can be verified without a filesystem or runtime.
pub fn execute(
  args : Array[String],
  read~ : (String) -> String?,
  write~ : (String, String) -> Bool,
  emit~ : (String) -> Unit,
) -> Int32 {
  if args.length() == 0 || args == ["help"] || args == ["--help"] {
    emit(HELP)
    return 0
  }
  if args == ["version"] {
    emit(@report.VERSION)
    return 0
  }
  if args == ["rules"] {
    for rule in @a11y.default_registry().rules() {
      emit(rule.id + " " + rule.severity.text() + " " + rule.title)
    }
    return 0
  }
  if args[0] == "contrast" {
    if args.length() != 3 {
      emit(HELP)
      return 2
    }
    return try {
      let ratio = @contrast.ratio(
        @contrast.parse(args[1]),
        @contrast.parse(args[2]),
      )
      emit("Contrast ratio: \{ratio}; AA normal: \{@contrast.passes(ratio)}")
      if @contrast.passes(ratio) {
        0
      } else {
        1
      }
    } catch {
      _ => {
        emit("Invalid or unsupported color")
        2
      }
    }
  }
  if args[0] != "check" {
    emit("Unknown command\n" + HELP)
    return 2
  }
  let files : Array[String] = []
  let config = @a11y.Config::new()
  let mut format = "text"
  let mut output : String? = None
  let mut threshold : @a11y.Severity = Error
  let mut positional = false
  for i = 1; i < args.length(); {
    let arg = args[i]
    if arg == "--" {
      positional = true
      continue i + 1
    }
    if !positional && arg.has_prefix("--") {
      guard i + 1 < args.length() else {
        emit("Missing option value: " + arg)
        return 2
      }
      let value = args[i + 1]
      match arg {
        "--format" => {
          if value != "text" && value != "json" {
            emit("Invalid format")
            return 2
          }
          format = value
        }
        "--severity" =>
          match value {
            "info" => threshold = Info
            "warning" => threshold = Warning
            "error" => threshold = Error
            _ => {
              emit("Invalid severity")
              return 2
            }
          }
        "--disable" => config.disabled.push(value)
        "--output" => output = Some(value)
        _ => {
          emit("Unknown option: " + arg)
          return 2
        }
      }
      continue i + 2
    } else {
      files.push(arg)
      continue i + 1
    }
  }
  if files.length() == 0 || files.length() > 100 {
    emit("Supply 1..100 explicit files")
    return 2
  }
  if output is Some(path) && files.contains(path) {
    emit("Output must differ from input paths")
    return 2
  }
  if @a11y.default_registry().validate_config(config) is Some(error) {
    emit(error)
    return 2
  }
  let cfg : @a11y.Config = { ..config, minimum: threshold, }
  let reports : Array[Json] = []
  let texts : Array[String] = []
  let mut code = 0
  for file in files {
    guard read(file) is Some(source) else {
      emit("Cannot read input or input exceeds limit: " + file)
      return 3
    }
    let analysis = @a11y.analyze(source, config=cfg) catch {
      _ => {
        emit("Input cannot be analyzed within resource limits: " + file)
        return 3
      }
    }
    if @report.fails(analysis.findings, threshold~) {
      code = 1
    }
    if format == "json" {
      reports.push(
        @report.json(
          analysis.findings,
          source=file,
          recovery_errors=analysis.recovery_errors,
        ),
      )
    } else {
      texts.push(
        @report.text(
          analysis.findings,
          source=file,
          recovery_errors=analysis.recovery_errors,
        ),
      )
    }
  }
  let rendered = if format == "json" {
    if reports.length() == 1 {
      reports[0].stringify(indent=2)
    } else {
      let batch : Json = { "schema_version": 1, "reports": Json(reports) }
      batch.stringify(indent=2)
    }
  } else {
    texts.join("\n")
  }
  if output is Some(path) {
    if !write(path, rendered) {
      emit("Cannot write output: " + path)
      return 3
    }
  } else {
    emit(rendered)
  }
  code
}
