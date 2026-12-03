///|
#derive(Debug, Eq)
pub(all) struct Issue {
  rule_id : String
  node : Int32
  message : String
}

///|
pub fn validate(doc : @model.Document) -> Array[Issue] {
  let out : Array[Issue] = []
  let owners : Map[Int32, Int32] = Map([])
  for i in 0..<doc.length() {
    let n = doc.node(i).unwrap()
    if n.tag == "" {
      continue
    }
    let explicit = doc.attr(i, "role").bind(@semantic.explicit_role)
    if doc.attr(i, "role") is Some(_) && explicit is None {
      out.push({
        rule_id: "ARIA001",
        node: i,
        message: "No recognized concrete role in role token list",
      })
    }
    let role = @semantic.role(doc, i)
    for key, value in n.attributes {
      if !key.has_prefix("aria-") {
        continue
      }
      match property(key) {
        None =>
          out.push({
            rule_id: "ARIA002",
            node: i,
            message: "Unknown ARIA attribute: " + key,
          })
        Some(p) => {
          let mixed_forbidden = key == "aria-checked" &&
            value == "mixed" &&
            (
              role == Some("radio") ||
              role == Some("switch") ||
              role == Some("menuitemradio")
            )
          if !valid_value(p, value) || mixed_forbidden {
            out.push({
              rule_id: "ARIA003",
              node: i,
              message: "Invalid value for " + key,
            })
          }
          if role is Some(r) && supports(r, key) == Some(false) {
            out.push({
              rule_id: "ARIA004",
              node: i,
              message: key + " is unsupported on " + r,
            })
          }
          if p.kind == Reference || p.kind == References {
            let seen : Map[String, Unit] = Map([])
            for id in @model.tokens(value) {
              let target = doc.by_id(id)
              if target is None || seen.contains(id) {
                out.push({
                  rule_id: "ARIA006",
                  node: i,
                  message: "Missing or repeated ID reference: " + id,
                })
              } else if key == "aria-owns" && target is Some(owned) {
                let message = if owns_ancestor(doc, i, owned) {
                  Some(
                    "aria-owns references its own element or a DOM ancestor: " +
                    id,
                  )
                } else if owners.contains(owned) {
                  Some(
                    "aria-owns names an element with another explicit owner: " +
                    id,
                  )
                } else {
                  owners[owned] = i
                  None
                }
                if message is Some(message) {
                  out.push({ rule_id: "ARIA006", node: i, message, })
                }
              }
              seen[id] = ()
            }
          }
        }
      }
    }
    if range_error(doc, i) is Some(message) {
      out.push({ rule_id: "ARIA003", node: i, message, })
    }
    if role is Some(r) {
      let keys = if r == "separator" &&
        !doc.hidden(i) &&
        (@semantic.native_focusable(doc, i) || has_numeric_tabindex(n)) {
        ["aria-valuenow"]
      } else if explicit is Some(_) {
        required(r)
      } else {
        []
      }
      let native = @semantic.native_role(doc, i)
      for key in keys {
        let native_satisfies = native == Some(r) &&
          (
            r == "heading" ||
            r == "meter" ||
            (n.tag == "input" && ["checkbox", "radio", "slider"].contains(r)) ||
            (n.tag == "select" && r == "combobox")
          )
        if !native_satisfies && doc.attr(i, key) is None {
          out.push({
            rule_id: "ARIA005",
            node: i,
            message: "Required ARIA property missing: " + key,
          })
        }
      }
    }
  }
  out
}

///|
fn owns_ancestor(doc : @model.Document, index : Int32, target : Int32) -> Bool {
  for current = Some(index); current is Some(i); {
    if i == target {
      return true
    }
    continue doc.node(i).bind(node => node.parent)
  }
  false
}

///|
fn has_numeric_tabindex(node : @model.Node) -> Bool {
  guard !node.attributes.contains("disabled") &&
    node.attributes.get("tabindex") is Some(value) else {
    return false
  }
  let _ = @string.parse_int(@model.normalize(value)) catch { _ => return false }
  true
}
