# Project description draft

MoonA11y is a MoonBit static accessibility toolkit that adapts existing MoonBit
HTML5 parsing into an indexed document model and applies reusable semantic,
name, ARIA and keyboard checks. Its core contribution is accessibility analysis,
not another generic HTML parser. There are 23 built-in rules and a custom-rule
registry with deterministic reports, severity configuration and disabled rules.

The CLI handles explicit file batches, text/JSON reporting, configuration errors
and documented exit codes. Color contrast is available as a separate opaque-color
API and CLI command. MoonBit implements all analysis, CLI orchestration and the
smoke test. JavaScript is restricted to the Node process/file boundary and the
benchmark timer.

Evidence: generated public interfaces, original positive/negative fixtures,
focused algorithm and boundary tests, scripts/smoke.mbtx and CI. A reproducible
benchmark uses realistic labelled-control trees at three sizes. Dependencies and
design sources are recorded in NOTICE and docs/ecosystem.md.

This description does not assert full standards conformance, complete browser
semantics, a particular LOC threshold, contest eligibility or acceptance. The
limitations document lists unsupported naming and ARIA combinations. Independent
human standards review remains required before stronger compatibility claims.
Confirm the current official contest's form and requirements before submitting.
