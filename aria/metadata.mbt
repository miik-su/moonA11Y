///|
#derive(Debug, Eq)
pub(all) enum ValueKind {
  Text
  Boolean
  Tristate
  Integer
  Number
  Tokens(Array[String])
  Reference
  References
}

///|
#derive(Debug)
pub(all) struct Property {
  name : String
  kind : ValueKind
  global : Bool
}

///|
pub fn property(name : String) -> Property? {
  let kind = match name {
    "aria-atomic"
    | "aria-busy"
    | "aria-disabled"
    | "aria-modal"
    | "aria-multiline"
    | "aria-multiselectable"
    | "aria-readonly"
    | "aria-required" => Boolean
    "aria-checked" | "aria-pressed" => Tristate
    "aria-expanded" | "aria-hidden" | "aria-selected" =>
      Tokens(["true", "false", "undefined"])
    "aria-level"
    | "aria-posinset"
    | "aria-setsize"
    | "aria-colcount"
    | "aria-colindex"
    | "aria-colspan"
    | "aria-rowcount"
    | "aria-rowindex"
    | "aria-rowspan" => Integer
    "aria-valuemin" | "aria-valuemax" | "aria-valuenow" => Number
    "aria-activedescendant" | "aria-errormessage" => Reference
    "aria-controls"
    | "aria-describedby"
    | "aria-details"
    | "aria-flowto"
    | "aria-labelledby"
    | "aria-owns" => References
    "aria-autocomplete" => Tokens(["none", "inline", "list", "both"])
    "aria-current" =>
      Tokens(["false", "true", "page", "step", "location", "date", "time"])
    "aria-dropeffect" => Text
    "aria-grabbed" => Tokens(["true", "false", "undefined"])
    "aria-haspopup" =>
      Tokens(["false", "true", "menu", "listbox", "tree", "grid", "dialog"])
    "aria-invalid" => Tokens(["false", "true", "grammar", "spelling"])
    "aria-live" => Tokens(["off", "polite", "assertive"])
    "aria-orientation" => Tokens(["horizontal", "vertical", "undefined"])
    "aria-sort" => Tokens(["none", "ascending", "descending", "other"])
    "aria-relevant" => Text
    "aria-label"
    | "aria-description"
    | "aria-roledescription"
    | "aria-placeholder"
    | "aria-valuetext"
    | "aria-keyshortcuts"
    | "aria-colindextext"
    | "aria-rowindextext" => Text
    _ => return None
  }
  let global = @model.tokens(
    "aria-atomic aria-busy aria-controls aria-current aria-describedby aria-details aria-disabled aria-dropeffect aria-errormessage aria-flowto aria-grabbed aria-haspopup aria-hidden aria-invalid aria-keyshortcuts aria-label aria-labelledby aria-live aria-owns aria-relevant aria-roledescription aria-description",
  ).contains(name)
  Some({ name, kind, global, })
}

///|
/// Returns None when compatibility metadata has not yet been implemented.
pub fn supports(role : String, prop : String) -> Bool? {
  if (prop == "aria-label" || prop == "aria-labelledby") &&
    @semantic.prohibits_name(role) {
    return Some(false)
  }
  if property(prop) is Some(p) && p.global {
    return Some(true)
  }
  let allowed = match role {
    "button" => "aria-expanded aria-pressed"
    "checkbox" | "switch" =>
      "aria-checked aria-expanded aria-readonly aria-required"
    "radio" => "aria-checked aria-posinset aria-setsize"
    "heading" => "aria-level"
    "slider" =>
      "aria-valuemin aria-valuemax aria-valuenow aria-valuetext aria-orientation aria-readonly"
    "spinbutton" =>
      "aria-valuemin aria-valuemax aria-valuenow aria-valuetext aria-activedescendant aria-readonly aria-required"
    "separator" | "scrollbar" =>
      "aria-valuemin aria-valuemax aria-valuenow aria-valuetext aria-orientation"
    "combobox" =>
      "aria-activedescendant aria-autocomplete aria-expanded aria-readonly aria-required"
    "textbox" | "searchbox" =>
      "aria-activedescendant aria-autocomplete aria-multiline aria-placeholder aria-readonly aria-required"
    "link" => "aria-expanded"
    "progressbar" | "meter" =>
      "aria-valuemin aria-valuemax aria-valuenow aria-valuetext"
    _ => return None
  }
  Some(@model.tokens(allowed).contains(prop))
}

///|
pub fn required(role : String) -> Array[String] {
  match role {
    "checkbox" | "radio" | "switch" | "menuitemcheckbox" | "menuitemradio" =>
      ["aria-checked"]
    "heading" => ["aria-level"]
    "slider" | "meter" => ["aria-valuenow"]
    "scrollbar" => ["aria-controls", "aria-valuenow"]
    "combobox" => ["aria-controls", "aria-expanded"]
    _ => []
  }
}

///|
pub fn valid_value(prop : Property, value : String) -> Bool {
  match prop.kind {
    Text =>
      if prop.name == "aria-relevant" || prop.name == "aria-dropeffect" {
        let allowed = if prop.name == "aria-relevant" {
          ["additions", "removals", "text", "all"]
        } else {
          ["copy", "execute", "link", "move", "none", "popup"]
        }
        let ts = @model.tokens(value)
        ts.length() > 0 && ts.iter().all(t => allowed.contains(t))
      } else {
        true
      }
    Boolean => value == "true" || value == "false"
    Tristate => ["true", "false", "mixed", "undefined"].contains(value)
    Tokens(allowed) => allowed.contains(value)
    Integer =>
      try {
        let n = @string.parse_int(value)
        if prop.name == "aria-colcount" ||
          prop.name == "aria-rowcount" ||
          prop.name == "aria-setsize" {
          n == -1 || n > 0
        } else if prop.name == "aria-rowspan" {
          n >= 0
        } else {
          n > 0
        }
      } catch {
        _ => false
      }
    Number => @string.parse_double(value).is_finite() catch { _ => false }
    Reference => @model.tokens(value).length() == 1
    References => @model.tokens(value).length() > 0
  }
}
