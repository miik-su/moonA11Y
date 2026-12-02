# Ecosystem and design sources (2026-12-02)

`moonbit-community/html` 0.2.4 already supplies HTML5 parsing. Its locally
available source and public interface will be evaluated before adapting it.
MoonA11y owns accessibility analysis rather than another HTML parser.

Architecture reference: https://github.com/dequelabs/axe-core (MPL-2.0).
We use the separation of rules, checks and reports as a design reference;
no axe implementation or test corpus is copied. Browser computed styles and
runtime checks remain outside the static engine.

Sources for independent implementations:
- https://www.w3.org/TR/wai-aria-1.2/ (Recommendation)
- https://www.w3.org/TR/accname-1.2/ (Working Draft, consulted 2026-12-02)
- https://www.w3.org/TR/WCAG22/
- https://www.w3.org/TR/html-aria/
- https://github.com/moonbit-community/html

This is a bounded survey, not proof that no competing MoonBit package exists.
JSON and testing come from MoonBit core. No CSS parser is needed because
contrast accepts explicit colors rather than inferring a CSS cascade.
