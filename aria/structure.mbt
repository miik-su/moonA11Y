///|
fn required_context(role : String) -> Array[String] {
  match role {
    "caption" => ["figure", "grid", "table", "treegrid"]
    "cell" | "columnheader" | "gridcell" | "rowheader" => ["row"]
    "listitem" => ["list", "directory"]
    "menuitem" | "menuitemcheckbox" | "menuitemradio" => ["menu", "menubar"]
    "option" => ["listbox"]
    "row" => ["grid", "rowgroup", "table", "treegrid"]
    "rowgroup" => ["grid", "table", "treegrid"]
    "tab" => ["tablist"]
    "treeitem" => ["tree"]
    _ => []
  }
}

///|
fn required_descendants(role : String) -> (Array[String], String) {
  match role {
    "grid" | "table" | "treegrid" => (["row"], "rowgroup")
    "rowgroup" => (["row"], "")
    "row" => (["cell", "columnheader", "gridcell", "rowheader"], "")
    "list" => (["listitem"], "")
    "listbox" => (["option"], "group")
    "menu" | "menubar" =>
      (["menuitem", "menuitemcheckbox", "menuitemradio"], "group")
    "tablist" => (["tab"], "")
    "tree" => (["treeitem"], "group")
    _ => ([], "")
  }
}

///|
fn has_owned_role(
  doc : @model.Document,
  tree : @semantic.Ownership,
  index : Int32,
  required : Array[String],
  wrapper : String,
) -> Bool {
  let pending = tree.children(index)
  while pending.pop() is Some(child) {
    if doc.hidden(child) {
      continue
    }
    match @semantic.role(doc, child) {
      Some(role) if required.contains(role) => return true
      None | Some("generic" | "none" | "presentation") =>
        for descendant in tree.children(child) {
          pending.push(descendant)
        }
      Some(role) if role == wrapper =>
        for descendant in tree.children(child) {
          pending.push(descendant)
        }
      _ => ()
    }
  }
  false
}

///|
fn check_role_structure(
  doc : @model.Document,
  tree : @semantic.Ownership,
  index : Int32,
  role : String,
  out : Array[Issue],
) -> Unit {
  if doc.hidden(index) {
    return
  }
  let required = required_context(role)
  let (owned, wrapper) = required_descendants(role)
  if required.length() == 0 && owned.length() == 0 {
    return
  }
  let mut context_found = required.length() == 0
  let mut busy = doc.attr(index, "aria-busy") == Some("true")
  for parent = tree.parent(index); parent is Some(i); {
    let parent_role = @semantic.role(doc, i).unwrap_or("")
    if required.contains(parent_role) ||
      (
        role == "option" &&
        parent_role == "combobox" &&
        doc.node(i).map(n => n.tag) == Some("select")
      ) {
      context_found = true
    }
    busy = busy || doc.attr(i, "aria-busy") == Some("true")
    if context_found && (busy || owned.length() == 0) {
      break
    }
    continue tree.parent(i)
  }
  if !context_found {
    out.push({
      rule_id: "ARIA007",
      node: index,
      message: role + " requires a containing " + required.join(" or "),
    })
  }
  if !busy &&
    owned.length() > 0 &&
    !has_owned_role(doc, tree, index, owned, wrapper) {
    out.push({
      rule_id: "ARIA008",
      node: index,
      message: role + " requires an owned " + owned.join(" or "),
    })
  }
}
