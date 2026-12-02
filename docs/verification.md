# Implementation evidence — 2026-12-02

Environment: Windows x64, MoonBit `0.1.20261126 (ccd306a)`, Node `v24.22.1`.
No unfiltered full-suite `moon test` command was run.

Completed local checks:

- Package-selected model, parser, semantic, name, ARIA, engine, HTML rules,
  keyboard, contrast, report and CLI tests at implementation time.
- Additional model/parser safety tests and 22 table-driven name-priority cases.
- `moon check --deny-warn`, `moon fmt --check`, `moon info`.
- Nine real Node CLI smoke cases via `scripts/smoke.mbtx`, including all four
  documented exit codes, batch JSON parsing and overwrite refusal.
- Real valid HTML: zero findings, zero recovery errors. Real invalid HTML:
  seven error findings at default error-only output threshold.

Remote evidence: [focused CI on 86c01b8](https://github.com/miik-su/moonA11Y/actions/runs/46881622795)
completed successfully. The preceding first run caught an omitted formatted
README example; the formatting change was committed and the rerun passed.

Performance command: `moon run cmd/benchmark --release`. Each size warms once
and measures three full HTML-to-findings analyses, asserting zero findings.

| Controls | Nodes | UTF-16 units | Observed milliseconds |
|---:|---:|---:|---|
| 10 | 55 | 697 | 2.965, 2.606, 2.127 |
| 100 | 505 | 6817 | 14.418, 12.206, 14.192 |
| 500 | 2505 | 35217 | 154.220, 157.539, 155.553 |

These are local measurements, not speed guarantees or cross-tool comparisons.
The current native-label lookup scans the document per control and is an
optimization candidate for large forms. No memory-use or deadline guarantee
is claimed. The smoke process timeout is a test harness bound, not an engine API.

All implementation and tests were AI-assisted. Human review and independent
browser differential testing have not been performed. The limits and supported
static subset are documented rather than represented as full conformance.
