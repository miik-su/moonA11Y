///|
/// Concrete WAI-ARIA 1.2 roles (abstract roles intentionally excluded).
pub fn valid_role(role : String) -> Bool {
  @model.tokens(
    "alert alertdialog application article banner blockquote button caption cell checkbox code columnheader combobox complementary contentinfo definition deletion dialog directory document emphasis feed figure form generic grid gridcell group heading img insertion link list listbox listitem log main marquee math menu menubar menuitem menuitemcheckbox menuitemradio meter navigation none note option paragraph presentation progressbar radio radiogroup region row rowgroup rowheader scrollbar search searchbox separator slider spinbutton status strong subscript superscript switch tab table tablist tabpanel term textbox time timer toolbar tooltip tree treegrid treeitem",
  ).contains(role)
}

///|
pub fn explicit_role(value : String) -> String? {
  for role in @model.tokens(value) {
    if valid_role(role) {
      return Some(role)
    }
  }
  None
}

///|
pub fn native_role(doc : @model.Document, index : Int32) -> String? {
  guard doc.node(index) is Some(n) else { return None }
  match n.tag {
    "button" | "summary" => Some("button")
    "a" | "area" =>
      if n.attributes.contains("href") {
        Some("link")
      } else {
        None
      }
    "img" =>
      if n.attributes.get("alt").map(@model.normalize) == Some("") &&
        !n.attributes.contains("aria-label") &&
        !n.attributes.contains("aria-labelledby") {
        Some("presentation")
      } else {
        Some("img")
      }
    "h1" | "h2" | "h3" | "h4" | "h5" | "h6" => Some("heading")
    "input" =>
      match n.attributes.get("type").unwrap_or("text").to_lower() {
        "hidden" => None
        "button" | "submit" | "reset" | "image" => Some("button")
        "checkbox" => Some("checkbox")
        "radio" => Some("radio")
        "range" => Some("slider")
        "number" => Some("spinbutton")
        "search" => Some("searchbox")
        _ => Some("textbox")
      }
    "textarea" => Some("textbox")
    "option" => Some("option")
    "optgroup" => Some("group")
    "select" =>
      if n.attributes.contains("multiple") {
        Some("listbox")
      } else {
        Some("combobox")
      }
    "main" => Some("main")
    "div" | "span" => Some("generic")
    "p" => Some("paragraph")
    "caption" | "code" | "strong" => Some(n.tag)
    "del" => Some("deletion")
    "em" => Some("emphasis")
    "ins" => Some("insertion")
    "sub" => Some("subscript")
    "sup" => Some("superscript")
    "meter" | "progress" =>
      Some(if n.tag == "meter" { "meter" } else { "progressbar" })
    "hr" => Some("separator")
    "nav" => Some("navigation")
    "aside" => Some("complementary")
    "ul" | "ol" => Some("list")
    "li" => Some("listitem")
    "table" => Some("table")
    "figure" => Some("figure")
    "thead" | "tbody" | "tfoot" => Some("rowgroup")
    "tr" => Some("row")
    "td" => Some("cell")
    "th" =>
      Some(
        if n.attributes.get("scope") == Some("row") ||
          n.attributes.get("scope") == Some("rowgroup") {
          "rowheader"
        } else {
          "columnheader"
        },
      )
    _ => None
  }
}

///|
/// WAI-ARIA 1.2 roles whose own accessible name is prohibited.
pub fn prohibits_name(role : String) -> Bool {
  match role {
    "caption"
    | "code"
    | "deletion"
    | "emphasis"
    | "generic"
    | "insertion"
    | "none"
    | "paragraph"
    | "presentation"
    | "strong"
    | "subscript"
    | "superscript" => true
    _ => false
  }
}

///|
pub fn role(doc : @model.Document, index : Int32) -> String? {
  match doc.attr(index, "role").bind(explicit_role) {
    Some(value) => Some(value)
    None => native_role(doc, index)
  }
}

///|
pub fn interactive_role(role : String) -> Bool {
  @model.tokens(
    "button checkbox combobox gridcell link listbox menuitem menuitemcheckbox menuitemradio option radio scrollbar searchbox slider spinbutton switch tab textbox treeitem",
  ).contains(role)
}

///|
pub fn native_focusable(doc : @model.Document, index : Int32) -> Bool {
  guard doc.node(index) is Some(n) else { return false }
  if n.attributes.contains("disabled") || doc.hidden(index) {
    return false
  }
  match n.tag {
    "button" | "select" | "textarea" | "summary" => true
    "input" => n.attributes.get("type").unwrap_or("text").to_lower() != "hidden"
    "a" | "area" => n.attributes.contains("href")
    _ => false
  }
}
