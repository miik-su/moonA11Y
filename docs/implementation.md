# Implementation plan

The supplied design conversation is the project brief. Time estimates are ignored.
Each stage is a separate, reviewable commit with focused validation.

1. Project, license and ecosystem survey.
2. Bounded document model and traversal.
3. Existing HTML5 parser adapter.
4. Native and explicit role semantics.
5. Accessible names and descriptions, reference and cycle handling.
6. ARIA metadata and validation.
7. Extensible registry, findings and configuration.
8. HTML structure and naming rules HTML001–HTML010.
9. Keyboard static hints.
10. Explicit color parsing and contrast calculations.
11. Versioned text and JSON reporting.
12. MoonBit CLI with file IO, batch checks and exit codes.
13. Focused CI, examples, security and contributor documentation.
14. Integration regressions and delivery evidence.

No full test suite is run for this request. Compiler checks, individual package tests,
and selected end-to-end cases are used. Competition acceptance is not claimed.

## Delivery status

Stages 1–14 have concrete source, interfaces, examples or evidence in the repo.
The initial release implements a documented static subset; completing a stage
does not mean complete implementation of all W3C semantics. See limitations.md
for remaining compatibility work and verification.md for measured results.
The initial design's larger test-count goals and independent human review remain
future work; they have not been silently treated as completed acceptance criteria.
