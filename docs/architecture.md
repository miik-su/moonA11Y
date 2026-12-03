# Architecture

`model` owns copied, parent-before-child nodes, adjacency and first-ID indexes.
`parser` adapts an upstream HTML5 arena with an explicit stack. Both can be
used independently of analysis. `semantic`, `name`, `aria` consume the model.
`engine` owns public rule/config/finding types and deterministic sorting.
`rules` and `keyboard` register built-in checks. The root facade assembles them.
`report` renders without mutating findings. `cli` receives IO callbacks; only
`cmd/moon-a11y/main.mbt` contains the Node host boundary.

Reports use schema_version=1. Additive fields may be introduced within version 1;
removal or semantic changes require a schema increment. Tool version follows the
module version. Severity ordering is info < warning < error. Source locations
are explicitly unknown. Custom rule IDs must be nonempty and unique.

The default registry contains ten HTML, eight ARIA and five keyboard rules.
The ARIA validator and embedded listbox computation share an ownership tree.
Invalid edges leave prior ownership intact.
Contrast is a separate API because static HTML does not supply computed colors.
