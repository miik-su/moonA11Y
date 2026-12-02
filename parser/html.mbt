///|
#derive(Debug)
pub struct Parsed {
  document : @model.Document
  recovery_errors : Int32
}

///|
/// Parse HTML5 with scripting disabled. Locations are unknown, not guessed.
pub fn parse(
  source : String,
  max_units~ : Int32 = 262144,
  max_nodes~ : Int32 = 20000,
  max_depth~ : Int32 = 128,
) -> Parsed raise @model.InputError {
  guard max_units > 0 && source.length() <= max_units else {
    raise @model.InvalidInput("input UTF-16 unit limit")
  }
  // The upstream parser allocates its arena before this adapter checks node count.
  // The input cap bounds that allocation; adaptation itself uses an explicit stack.
  let (raw, errors) = @html.parse_with_errors(source)
  let nodes : Array[@model.Node] = []
  let stack : Array[(Int32, Int32?, Int32)] = [(0, None, 0)]
  while stack.length() > 0 {
    let (id, parent, depth) = stack.pop().unwrap()
    guard depth <= max_depth && nodes.length() < max_nodes else {
      raise @model.InvalidInput("HTML tree resource limit")
    }
    let mut next_parent = parent
    match raw.get_node(id) {
      Some(@html.Node::ElementNode(e)) => {
        next_parent = Some(nodes.length())
        nodes.push({
          tag: e.tag_name,
          attributes: Map::from_array(e.attributes),
          text: "",
          parent,
        })
      }
      Some(@html.Node::TextNode(text)) =>
        nodes.push({ tag: "", attributes: Map([]), text, parent, })
      _ => ()
    }
    let children = raw.get_children(id)
    for i = children.length() - 1; i >= 0; i = i - 1 {
      stack.push((children[i], next_parent, depth + 1))
    }
  }
  {
    document: @model.Document::new(nodes, max_nodes~, max_depth~),
    recovery_errors: errors.length(),
  }
}
