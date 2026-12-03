///|
// Read author-provided initial values from the static document.
fn embedded_value(
  doc : @model.Document,
  index : Int32,
  node : @model.Node,
) -> String? {
  match name_role(doc, index) {
    "textbox" | "searchbox" =>
      match node.tag {
        "input" => Some(doc.attr(index, "value").unwrap_or(""))
        "textarea" => {
          let text = StringBuilder()
          for child in doc.children(index) {
            if doc.node(child) is Some(n) && n.tag == "" {
              text.write_string(n.text)
            }
          }
          Some(text.to_string())
        }
        _ => None
      }
    "slider" | "spinbutton" | "scrollbar" => {
      for key in ["aria-valuetext", "aria-valuenow"] {
        if doc.attr(index, key) is Some(value) {
          return Some(value)
        }
      }
      if node.tag == "input" {
        doc.attr(index, "value")
      } else {
        None
      }
    }
    _ => None
  }
}
