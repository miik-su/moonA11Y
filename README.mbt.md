# Library quick start

```mbt check
///|
test "analyze a complete document" {
  let result = @moona11y.analyze(
    "<!doctype html><html lang=en><h1>Demo</h1><button>Save</button>",
  )
  assert_eq(result.findings.length(), 0)
}
```

For custom checks construct `default_registry()`, register a public `Rule`,
parse with `miik-su/moona11y/parser`, then call `Registry::analyze`.
See the generated package interfaces for exact public signatures.
