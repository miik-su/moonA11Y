# Contributing

Use a recent MoonBit toolchain and Node 22+. `moon update`, then `moon check`.
Run only the relevant package tests for a focused change, for example
`moon test -p name`. Add a regression when fixing a semantic bug.
Run `moon fmt` and `moon info`; review generated interface diffs.

New rules need stable IDs, applicability, severity, a normative or clearly
identified best-practice reference, advice, and positive/negative tests.
Do not claim a static hint proves WCAG failure. Do not import test corpora
without recording source and license. Use .mbtx for developer automation.
Use clear feature-sized commits. Keep discussion respectful and constructive.

AI assistance must be disclosed in implementation evidence. Compiler and tests
are required; neither AI review nor a passing test is a conformance certificate.
