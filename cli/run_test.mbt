///|
test "CLI focused exit codes batch options output and failure modes" {
  let outputs : Array[String] = []
  let read = fn(path) {
    if path == "good" {
      Some("<!doctype html><html lang=en><h1>Title</h1><button>Go</button>")
    } else if path == "bad" {
      Some("<button></button>")
    } else {
      None
    }
  }
  let write = fn(_path, text) {
    outputs.push(text)
    true
  }
  let emit = fn(text) { outputs.push(text) }
  assert_eq(@cli.execute(["check", "good"], read~, write~, emit~), 0)
  assert_eq(@cli.execute(["check", "bad"], read~, write~, emit~), 1)
  assert_eq(@cli.execute(["check", "missing"], read~, write~, emit~), 3)
  assert_eq(
    @cli.execute(["check", "good", "--format", "xml"], read~, write~, emit~),
    2,
  )
  assert_eq(
    @cli.execute(["check", "good", "--disable", "typo"], read~, write~, emit~),
    2,
  )
  assert_eq(
    @cli.execute(
      ["check", "good", "bad", "--format", "json", "--output", "report"],
      read~,
      write~,
      emit~,
    ),
    1,
  )
  assert_true(outputs.last().unwrap().contains("\"reports\""))
  assert_eq(
    @cli.execute(["check", "good", "--output", "good"], read~, write~, emit~),
    2,
  )
}
