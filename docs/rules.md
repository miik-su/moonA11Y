# Rule catalogue

| ID | Meaning | Default |
|---|---|---|
| HTML001 | Image without effective alternative | error |
| HTML002 | Conflicting empty alt intent | warning |
| HTML003 | Heading level jump | warning |
| HTML004 | Missing visible h1 in a document | info |
| HTML005 | Unnamed link | error |
| HTML006 | Unnamed button | error |
| HTML007 | Unnamed form control | error |
| HTML008 | Duplicate ID | warning |
| HTML009 | Known nested native interactive controls | warning |
| HTML010 | Missing html language | error |
| ARIA001 | No recognized concrete role token | error |
| ARIA002 | Unknown property | error |
| ARIA003 | Invalid property value or inconsistent explicit numeric bounds | error |
| ARIA004 | Unsupported property on covered role | error |
| ARIA005 | Missing covered required property | error |
| ARIA006 | Missing/repeated ID reference, invalid active descendant, or invalid ownership edge | error |
| ARIA007 | Missing required context role for a covered explicit ARIA role | error |
| ARIA008 | Missing required owned role for a covered explicit ARIA role | error |
| KEY001 | Positive tabindex | warning |
| KEY002 | Custom widget without static focus mechanism | warning |
| KEY003 | Presentational role on explicit focus target | warning |
| KEY004 | Invalid tabindex | warning |
| KEY005 | Focusable noninteractive element | warning |

Full executable metadata is returned by `default_registry().rules()` including
applicability, advice and references. `moon run cmd/moon-a11y -- rules` lists IDs.
HTML001/005/006/007 depend on the documented static name subset. Hidden nodes
are excluded from naming/interaction checks; structural duplicate IDs and ARIA
syntax are still checked. HTML003/004/008/009 and all KEY findings are review
signals, not automatic WCAG compliance decisions.

Standards: https://www.w3.org/TR/WCAG22/ and
https://www.w3.org/TR/wai-aria-1.2/. See limitations for unsupported semantics.

To extend, register a Rule with a unique ID and a `(Document)->Array[Diagnostic]`
callback. Registry configuration supports disabled IDs, severity overrides and
minimum severity. Validate configuration before running custom registries.
