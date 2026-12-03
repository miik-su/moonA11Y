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
              if doc.by_id(id) is None || seen.contains(id) {
                out.push({
                  rule_id: "ARIA006",
                  node: i,
                  message: "Missing or repeated ID reference: " + id,
                })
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
    if explicit is Some(r) {
      for key in required(r) {
        let native_satisfies = (
            r == "heading" && @semantic.native_role(doc, i) == Some("heading")
          ) ||
          (
            (
              r == "checkbox" ||
              r == "radio" ||
              r == "slider" ||
              r == "spinbutton"
            ) &&
            n.tag == "input" &&
            @semantic.native_role(doc, i) == Some(r)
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
