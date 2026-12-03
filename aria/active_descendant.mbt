///|
fn check_active_descendant(
  doc : @model.Document,
  tree : @semantic.Ownership,
  index : Int32,
  role : String,
) -> Bool {
  guard doc.attr(index, "aria-activedescendant") is Some(raw) else {
    return true
  }
  guard @model.tokens(raw) is [id] && doc.by_id(id) is Some(target) else {
    // The value and IDREF checks already report malformed or unresolved values.
    return true
  }
  if target == index {
    return false
  }
  if is_owned_by(tree, target, index) {
    return true
  }
  if ["combobox", "textbox", "searchbox"].contains(role) {
    for id in @model.tokens(doc.attr(index, "aria-controls").unwrap_or("")) {
      if doc.by_id(id) is Some(popup) &&
        popup != index &&
        is_owned_by(tree, target, popup) {
        return true
      }
    }
  }
  false
}

///|
fn is_owned_by(
  tree : @semantic.Ownership,
  target : Int32,
  owner : Int32,
) -> Bool {
  for parent = tree.parent(target); parent is Some(i); {
    if i == owner {
      return true
    }
    continue tree.parent(i)
  }
  false
}
