///|
fn Context::selection_value(
  self : Context,
  index : Int32,
  node : @model.Node,
  referenced : Bool,
  include_hidden : Bool,
  excluded : Int32?,
) -> String {
  let native = node.tag == "select"
  let multiple = node.attributes.contains("multiple")
  let selected : Array[Int32] = []
  let mut first_enabled = None
  let stack : Array[(Int32, Bool)] = []
  let seen : Map[Int32, Unit] = Map([])
  seen[index] = ()
  self.push_option_children(index, native, false, stack)
  while stack.pop() is Some((id, disabled_group)) {
    if self.budget <= 0 {
      self.truncated = true
      break
    }
    self.budget -= 1
    if seen.contains(id) {
      continue
    }
    seen[id] = ()
    guard self.doc.node(id) is Some(item) else { continue }
    if item.tag == "" ||
      item.tag == "select" ||
      item.tag == "datalist" ||
      (!native && name_role(self.doc, id) == "listbox") {
      continue
    }
    let is_option = if native {
      item.tag == "option"
    } else {
      name_role(self.doc, id) == "option"
    }
    if is_option {
      if native {
        if first_enabled is None &&
          !disabled_group &&
          !item.attributes.contains("disabled") {
          first_enabled = Some(id)
        }
        if item.attributes.contains("selected") {
          if !multiple {
            selected.clear()
          }
          selected.push(id)
        }
      } else if item.attributes.get("aria-selected") == Some("true") &&
        (include_hidden || !self.doc.hidden(id)) {
        selected.push(id)
      }
      continue
    }
    let disabled = disabled_group ||
      (item.tag == "optgroup" && item.attributes.contains("disabled"))
    self.push_option_children(id, native, disabled, stack)
  }
  if native &&
    !multiple &&
    selected.length() == 0 &&
    select_display_size(node) == 1 &&
    first_enabled is Some(id) {
    selected.push(id)
  }
  let parts : Array[String] = []
  for id in selected {
    let (text, _) = self.compute(id, referenced, include_hidden, true, excluded)
    parts.push(text)
  }
  @model.normalize(parts.join(" "))
}

///|
fn Context::push_option_children(
  self : Context,
  parent : Int32,
  native : Bool,
  disabled : Bool,
  stack : Array[(Int32, Bool)],
) -> Unit {
  if !native {
    let ids = @model.tokens(self.doc.attr(parent, "aria-owns").unwrap_or(""))
    for i = ids.length() - 1; i >= 0; i = i - 1 {
      if self.doc.by_id(ids[i]) is Some(id) {
        stack.push((id, false))
      }
    }
  }
  let children = self.doc.children(parent)
  for i = children.length() - 1; i >= 0; i = i - 1 {
    stack.push((children[i], disabled))
  }
}

///|
fn select_display_size(node : @model.Node) -> Int32 {
  let text = @model.normalize(node.attributes.get("size").unwrap_or(""))
  let size = @string.parse_int(text) catch { _ => 0 }
  if size > 0 {
    size
  } else {
    1
  }
}
