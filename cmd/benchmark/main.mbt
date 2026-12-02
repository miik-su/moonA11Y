///|
extern "js" fn milliseconds() -> Double =
  #|() => performance.now()

///|
fn main raise {
  let samples : Array[Json] = []
  for controls in [10, 100, 500] {
    let source = StringBuilder()
    source <+ "<!doctype html><html lang=en><h1>Benchmark</h1>"
    for i in 0..<controls {
      source <+
        "<label for=i\{i}>Account \{i}</label><input id=i\{i}><button>Save</button>"
    }
    let html = source.to_string()
    // Warm the parser and analyzer before recording three repeatable samples.
    let warm = @a11y.analyze(html)
    assert_eq(warm.findings.length(), 0)
    let elapsed : Array[Double] = []
    for _ in 0..<3 {
      let start = milliseconds()
      let result = @a11y.analyze(html)
      elapsed.push(milliseconds() - start)
      assert_eq(result.findings.length(), 0)
    }
    samples.push({
      "controls": Json(controls),
      "nodes": Json(warm.nodes),
      "input_utf16_units": Json(html.length()),
      "elapsed_ms": Json(elapsed),
    })
  }
  let report : Json = {
    "tool": "MoonA11y",
    "benchmark": "labelled-controls-v1",
    "iterations": 3,
    "samples": Json(samples),
  }
  println(report.stringify(indent=2))
}
