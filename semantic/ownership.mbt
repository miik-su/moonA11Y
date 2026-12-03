///|
pub(all) struct OwnershipIssue {
  node : Int32
  message : String
}

///|
pub struct Ownership {
  priv parents : Array[Int32?]
  priv children : Array[Array[Int32]]
  priv issues : Array[OwnershipIssue]
}

///|
/// Build the static ownership tree. Invalid references leave the current tree
/// intact. Competing claims are resolved in document order for diagnostics.
pub fn Ownership::new(doc : @model.Document) -> Ownership {
  let parents = Array::makei(doc.length(), i => doc.node(i).bind(n => n.parent))
  let explicit : Map[Int32, Int32] = Map([])
  let claimed : Array[(Int32, Int32)] = []
  let issues : Array[OwnershipIssue] = []
  for owner in 0..<doc.length() {
    guard doc.attr(owner, "aria-owns") is Some(raw) else { continue }
    let seen : Map[String, Unit] = Map([])
    for id in @model.tokens(raw) {
      let target = doc.by_id(id)
      if seen.contains(id) || target is None {
        issues.push({
          node: owner,
          message: "Missing or repeated ID reference: " + id,
        })
      } else if target is Some(child) {
        let message = if explicit.contains(child) {
          "aria-owns names an element with another explicit owner: " + id
        } else if reaches(parents, owner, child) {
          "aria-owns would create an ownership cycle: " + id
        } else {
          parents[child] = Some(owner)
          explicit[child] = owner
          claimed.push((owner, child))
          ""
        }
        if message != "" {
          issues.push({ node: owner, message, })
        }
      }
      seen[id] = ()
    }
  }
  let children = Array::makei(doc.length(), _ => [])
  for child, parent in parents {
    if parent is Some(owner) && !explicit.contains(child) {
      children[owner].push(child)
    }
  }
  for (owner, child) in claimed {
    children[owner].push(child)
  }
  { parents, children, issues, }
}

///|
fn reaches(parents : Array[Int32?], start : Int32, target : Int32) -> Bool {
  for current = Some(start); current is Some(index); {
    if index == target {
      return true
    }
    continue parents.get(index).bind(x => x)
  }
  false
}

///|
pub fn Ownership::parent(self : Ownership, node : Int32) -> Int32? {
  self.parents.get(node).bind(x => x)
}

///|
pub fn Ownership::children(self : Ownership, owner : Int32) -> Array[Int32] {
  self.children.get(owner).map(items => items.copy()).unwrap_or_else(() => [])
}

///|
pub fn Ownership::issues(self : Ownership) -> Array[OwnershipIssue] {
  self.issues.copy()
}
