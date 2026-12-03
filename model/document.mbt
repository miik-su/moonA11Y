///|
#derive(Debug, Eq)
pub(all) struct Node {
  tag : String
  attributes : Map[String, String]
  text : String
  parent : Int32?
}

///|
#derive(Debug)
pub struct Document {
  priv nodes : Array[Node]
  priv children : Array[Array[Int32]]
  priv ids : Map[String, Int32]
  priv labels : Map[Int32, Array[Int32]]
}

///|
#derive(Debug)
pub(all) suberror InputError {
  InvalidInput(String)
}

///|
/// Parents must precede children. Text nodes have an empty tag.
pub fn Document::new(
  nodes : Array[Node],
  max_nodes~ : Int32 = 20000,
  max_depth~ : Int32 = 128,
) -> Document raise InputError {
  guard nodes.length() <= max_nodes && max_nodes > 0 && max_depth > 0 else {
    raise InvalidInput("node limit or invalid limits")
  }
  let copied : Array[Node] = []
  let children = Array::makei(nodes.length(), _ => [])
  let depths : Array[Int32] = []
  let ids : Map[String, Int32] = Map([])
  for i, node in nodes {
    let depth = match node.parent {
      None => 0
      Some(p) => {
        guard p >= 0 && p < i else {
          raise InvalidInput("parent must precede child")
        }
        children[p].push(i)
        depths[p] + 1
      }
    }
    guard depth <= max_depth else { raise InvalidInput("depth limit") }
    depths.push(depth)
    let attrs : Map[String, String] = Map([])
    for key, value in node.attributes {
      attrs[key.to_lower()] = value
    }
    copied.push({
      tag: node.tag.to_lower(),
      attributes: attrs,
      text: node.text,
      parent: node.parent,
    })
    if attrs.get("id") is Some(id) && id != "" && !ids.contains(id) {
      ids[id] = i
    }
  }
  let labels : Map[Int32, Array[Int32]] = Map([])
  let implicit_targets : Map[Int32, Int32] = Map([])
  for i, node in copied {
    if !is_labelable(node) {
      continue
    }
    for parent = node.parent; parent is Some(j); {
      let ancestor = copied[j]
      if ancestor.tag == "label" &&
        !ancestor.attributes.contains("for") &&
        !implicit_targets.contains(j) {
        implicit_targets[j] = i
      }
      continue ancestor.parent
    }
  }
  for i, node in copied {
    if node.tag != "label" {
      continue
    }
    let target = match node.attributes.get("for") {
      Some(id) => ids.get(id).filter(j => is_labelable(copied[j]))
      None => implicit_targets.get(i)
    }
    if target is Some(j) {
      let associated = labels.get(j).unwrap_or_else(() => [])
      associated.push(i)
      labels[j] = associated
    }
  }
  { nodes: copied, children, ids, labels, }
}

///|
fn is_labelable(node : Node) -> Bool {
  match node.tag {
    "button" | "meter" | "output" | "progress" | "select" | "textarea" => true
    "input" => node.attributes.get("type").unwrap_or("").to_lower() != "hidden"
    _ => false
  }
}

///|
/// Associated HTML labels in document order.
pub fn Document::labels(self : Document, index : Int32) -> Array[Int32] {
  self.labels.get(index).map(items => items.copy()).unwrap_or_else(() => [])
}

///|
pub fn Document::length(self : Document) -> Int32 {
  self.nodes.length()
}

///|
pub fn Document::node(self : Document, index : Int32) -> Node? {
  self.nodes.get(index).map(n => { ..n, attributes: n.attributes.copy(), })
}

///|
pub fn Document::children(self : Document, index : Int32) -> Array[Int32] {
  self.children.get(index).map(a => a.copy()).unwrap_or([])
}

///|
pub fn Document::by_id(self : Document, id : String) -> Int32? {
  self.ids.get(id)
}

///|
pub fn Document::attr(self : Document, index : Int32, name : String) -> String? {
  self.nodes.get(index).bind(n => n.attributes.get(name))
}

///|
pub fn Document::hidden(self : Document, index : Int32) -> Bool {
  for current = Some(index); current is Some(i); {
    guard self.nodes.get(i) is Some(n) else { return true }
    if n.attributes.contains("hidden") ||
      n.attributes.contains("inert") ||
      n.attributes.get("aria-hidden") == Some("true") ||
      n.tag == "script" ||
      n.tag == "style" ||
      n.tag == "template" {
      return true
    }
    continue n.parent
  }
  false
}

///|
pub fn tokens(value : String) -> Array[String] {
  let out : Array[String] = []
  let word = StringBuilder()
  for c in value {
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\u{000C}' {
      if !word.is_empty() {
        out.push(word.to_string())
        word.reset()
      }
    } else {
      word.write_char(c)
    }
  }
  if !word.is_empty() {
    out.push(word.to_string())
  }
  out
}

///|
pub fn normalize(value : String) -> String {
  tokens(value).join(" ")
}
