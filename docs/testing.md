# Focused verification

Per request no full-suite invocation is used. Packages are checked individually
when implemented; subsequent changes rerun only affected cases/packages.

- `moon check --deny-warn`: compilation and diagnostics.
- `moon test -p model` and `moon test -p parser`: ownership, limits, malformed HTML.
- `moon test -p name`: priority, hidden references, native labels and cycles.
- `moon test -p aria`: metadata and role/property validation.
- `moon test -p rules`: positive and negative HTML findings.
- `moon test -p keyboard`: static focus distinctions.
- `moon test -p contrast`: black/white, symmetry, thresholds and rejected inputs.
- `moon test -p report`: JSON roundtrip, escaping, summaries and severity.
- `moon test -p cli`: injected IO, options, batching and error paths.
- `moon test -p miik-su/moona11y`: runnable library documentation.
- `moon run scripts/smoke.mbtx`: builds the JS CLI and checks nine actual Node
  process invocations, JSON parsing and exit codes 0/1/2/3. Timeout per process:
  30 seconds. Output overwrite refusal is also tested against README.md.
- `moon fmt --check` and `moon info`: formatting and generated public interfaces.
- `moon run cmd/benchmark --release`: bounded synthetic labelled-control trees,
  warmup and three elapsed-time samples at each size; no full test-suite run.

Recorded results are in [verification.md](verification.md).

CI deliberately selects critical name/ARIA/contrast/CLI packages plus the smoke
script. It does not run `moon test` without a package selector. CI uses the latest
toolchain so upstream compatibility changes are visible; local evidence records
the actual toolchain used rather than claiming a pinned compiler build.

All fixtures and expected outcomes are original, written from documented behavior
and cited W3C sources. No third-party test corpus or coverage percentage is claimed.
The initial design's 150-case target is not yet met. Independent human review and
browser differential conformance testing remain outstanding compatibility work.
