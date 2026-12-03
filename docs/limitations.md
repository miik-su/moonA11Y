# Static scope and limits

This release is a useful static subset, not a full AccName/ARIA implementation,
browser accessibility tree, WCAG certification or screen reader simulator.

- HTML5 parsing: `moonbit-community/html` 0.2.4, scripting disabled. Malformed
  HTML is recovered; the report includes a recovery error count. Element source
  ranges are not exposed by the parser. `location` is null, `node` is a stable
  preorder index for the same input and parser version. No fabricated line numbers.
- Input default: 262144 UTF-16 units; 20000 adapted nodes; depth 128. CLI reads at
  most 524288 UTF-8 bytes, requires regular files and rejects invalid UTF-8.
  The upstream parser allocates before node/depth validation. This is not an
  execution-time or upstream memory guarantee. Use process limits for untrusted
  batch workloads. 100 explicit file paths maximum per invocation.
- Name computation covers author IDREF names, aria-label, native labels,
  image and area alt, input button values, fieldset legend, table caption,
  supported name-from-content roles, title and text-control placeholder fallbacks.
  Supported embedded controls contribute static textbox and range values, native
  select initial selections and ARIA listbox options marked aria-selected.
  A directly referenced hidden name or description root can
  contribute its hidden subtree. Visible roots skip hidden descendants.
  Path protection and a
  40000-visit budget / 128-call limit prevent reference recursion. Truncation
  is exposed. Not implemented: computed CSS, pseudo-elements, shadow DOM,
  SVG naming, live control values, and all
  host-language mappings. Inline text node spacing is normalized
  with separators, which may differ from browser text alternatives.
- ARIA: concrete 1.2 role token fallback, property/value definitions, selected
  role compatibility and required properties, naming prohibitions for mapped
  roles, missing/repeated IDREFs and invalid ownership edges. Required context
  and owned-role checks target explicit ARIA roles and recognize mapped native
  containers and children. Missing owned roles are deferred during aria-busy.
  Compatibility returns unknown for roles without metadata. The static checks
  model selected role relationships, implicit roles and HTML hidden states.
  Remaining coverage includes implicit state inheritance, full presentational
  role conflict resolution and the ARIA-in-HTML prohibited-role matrix.
  The analyzer treats aria-description as an extension.

Coverage follows the [AccName 1.2 computation steps](https://www.w3.org/TR/accname-1.2/#computation-steps),
[HTML-AAM name mappings](https://www.w3.org/TR/html-aam-1.0/#accessible-name-and-description-computation),
and [WAI-ARIA 1.2](https://www.w3.org/TR/wai-aria-1.2/).
- Keyboard findings are manual-review warnings. Roving tabindex, event handler
  behavior and actual tab order require runtime testing. Negative tabindex on a
  custom widget is accepted as a programmatic focus mechanism.
- Contrast supports opaque #rgb, #rrggbb, rgb(integer,integer,integer). No
  cascade, named colors, percentages, alpha, gradients or automatic page contrast
  detection. Call the contrast API or CLI with known computed opaque colors.
- HTML001 checks absence of an effective alternative, not merely missing alt
  syntax; ARIA names/presentational roles can suppress it. Empty alt can be valid.
- Rules are trusted code. Registry callbacks are not sandboxed and have no
  timeout. Library users must call validate_config before Registry::analyze.
- CLI output uses exclusive creation and refuses an existing file, including
  aliased input paths. It does not recursively scan directories or fetch URLs.

These gaps remain future compatibility work and must not be described as tested
conformance. The initial design's large test-count targets are future goals.
