///|
#derive(Debug, Eq)
pub(all) struct Name {
  text : String
  source : String
  truncated : Bool
}

///|
priv struct Context {
  doc : @model.Document
  widget_root : Int32?
  mut ownership : @semantic.Ownership?
  path : Array[Int32]
  mut budget : Int32
  mut truncated : Bool
}

///|
fn Context::compute(
  self : Context,
  i : Int32,
  referenced : Bool,
  include_hidden : Bool,
  contents : Bool,
  excluded : Int32?,
) -> (String, String) {
  if self.budget <= 0 || self.path.length() >= 128 {
    self.truncated = true
    return ("", "limit")
  }
  self.budget -= 1
  if self.path.contains(i) || excluded == Some(i) {
    return ("", "cycle")
  }
  guard self.doc.node(i) is Some(n) else { return ("", "none") }
  if !include_hidden && self.doc.hidden(i) {
    return ("", "hidden")
  }
  self.path.push(i)
  let result = self.calculate(
    i, n, referenced, include_hidden, contents, excluded,
  )
  let _ = self.path.pop()
  result
}

///|
fn Context::calculate(
  self : Context,
  i : Int32,
  n : @model.Node,
  referenced : Bool,
  include_hidden : Bool,
  contents : Bool,
  excluded : Int32?,
) -> (String, String) {
  if n.tag == "" {
    return (n.text, "text")
  }
  if !referenced && self.doc.attr(i, "aria-labelledby") is Some(refs) {
    let parts : Array[String] = []
    let seen : Map[Int32, Unit] = Map([])
    for id in @model.tokens(refs) {
      if self.doc.by_id(id) is Some(target) && !seen.contains(target) {
        seen[target] = ()
        // Self reference can use aria-label/content, but cannot recurse labelledby.
        let (text, _) = if target == i {
          self.calculate(i, n, true, include_hidden, true, excluded)
        } else {
          self.compute(target, true, self.doc.hidden(target), true, excluded)
        }
        parts.push(text)
      }
    }
    let text = @model.normalize(parts.join(" "))
    if text != "" {
      return (text, "aria-labelledby")
    }
  }
  if contents && self.widget_root is Some(root) && i != root {
    if n.tag == "select" || name_role(self.doc, i) == "listbox" {
      return (
        self.selection_value(i, n, referenced, include_hidden, excluded),
        "embedded-value",
      )
    }
    if embedded_value(self.doc, i, n) is Some(value) {
      return (value, "embedded-value")
    }
  }
  if self.doc.attr(i, "aria-label") is Some(label) &&
    @model.normalize(label) != "" {
    return (@model.normalize(label), "aria-label")
  }
  if n.tag == "img" || n.tag == "area" {
    if self.doc.attr(i, "alt") is Some(alt) {
      let text = @model.normalize(alt)
      if n.tag == "img" || text != "" {
        return (text, "alt")
      }
    }
  }
  if n.tag == "option" &&
    self.doc.attr(i, "label") is Some(label) &&
    @model.normalize(label) != "" {
    return (@model.normalize(label), "label")
  }
  let input_type = if n.tag == "input" {
    self.doc.attr(i, "type").unwrap_or("text").to_lower()
  } else {
    ""
  }
  if n.tag == "button" ||
    n.tag == "input" ||
    n.tag == "textarea" ||
    n.tag == "select" ||
    n.tag == "meter" ||
    n.tag == "progress" ||
    n.tag == "output" {
    let labels : Array[String] = []
    for j in self.doc.labels(i) {
      let (label, _) = self.compute(
        j,
        referenced,
        self.doc.hidden(j),
        true,
        Some(i),
      )
      labels.push(label)
    }
    let label = @model.normalize(labels.join(" "))
    if label != "" {
      return (label, "label")
    }
    match input_type {
      "submit" | "reset" | "button" => {
        let value = self.doc.attr(i, "value")
        let fallback = if input_type == "submit" {
          "Submit"
        } else if input_type == "reset" {
          "Reset"
        } else {
          ""
        }
        let text = @model.normalize(value.unwrap_or(fallback))
        if text != "" {
          return (text, if value is Some(_) { "value" } else { "default" })
        }
      }
      "image" => {
        let text = @model.normalize(self.doc.attr(i, "alt").unwrap_or(""))
        if text != "" {
          return (text, "alt")
        }
      }
      _ => ()
    }
  }
  let native_caption = match n.tag {
    "fieldset" => "legend"
    "table" => "caption"
    _ => ""
  }
  if native_caption != "" {
    for child in self.doc.children(i) {
      if self.doc.node(child).unwrap().tag == native_caption {
        let (text, _) = self.compute(
          child, referenced, include_hidden, true, excluded,
        )
        if @model.normalize(text) != "" {
          return (text, native_caption)
        }
        break
      }
    }
  }
  let role = name_role(self.doc, i)
  if contents ||
    @model.tokens(
      "button link heading checkbox radio switch menuitem menuitemcheckbox menuitemradio option tab treeitem cell gridcell rowheader columnheader",
    ).contains(role) {
    let parts : Array[String] = []
    for child in self.doc.children(i) {
      let (text, _) = self.compute(
        child, referenced, include_hidden, true, excluded,
      )
      parts.push(text)
    }
    let text = @model.normalize(parts.join(" "))
    if text != "" {
      return (text, "contents")
    }
  }
  if self.doc.attr(i, "title") is Some(title) && @model.normalize(title) != "" {
    return (@model.normalize(title), "title")
  }
  if input_type == "image" {
    return ("Submit", "default")
  }
  if n.tag == "textarea" ||
    ["text", "search", "tel", "url", "email", "password", "number"].contains(
      input_type,
    ) {
    for attribute in ["placeholder", "aria-placeholder"] {
      let text = @model.normalize(self.doc.attr(i, attribute).unwrap_or(""))
      if text != "" {
        return (text, attribute)
      }
    }
  }
  ("", "none")
}

///|
/// Static subset of AccName 1.2; truncated results require manual review.
pub fn compute(doc : @model.Document, index : Int32) -> Name {
  let role = name_role(doc, index)
  if @semantic.prohibits_name(role) {
    return { text: "", source: "none", truncated: false, }
  }
  let widget_root = if @semantic.interactive_role(role) {
    Some(index)
  } else {
    None
  }
  let ctx = Context::{
    doc,
    widget_root,
    ownership: None,
    path: [],
    budget: 40000,
    truncated: false,
  }
  let (text, source) = ctx.compute(index, false, false, false, None)
  { text: @model.normalize(text), source, truncated: ctx.truncated, }
}

///|
fn name_role(doc : @model.Document, index : Int32) -> String {
  let role = @semantic.role(doc, index).unwrap_or("")
  if (role == "presentation" || role == "none") &&
    @semantic.native_focusable(doc, index) {
    return @semantic.native_role(doc, index).unwrap_or("")
  }
  role
}

///|
pub fn description(doc : @model.Document, index : Int32) -> Name {
  let ctx = Context::{
    doc,
    widget_root: None,
    ownership: None,
    path: [],
    budget: 40000,
    truncated: false,
  }
  let refs = @model.tokens(doc.attr(index, "aria-describedby").unwrap_or(""))
  let parts : Array[String] = []
  let seen : Map[Int32, Unit] = Map([])
  for id in refs {
    if doc.by_id(id) is Some(i) && !seen.contains(i) {
      seen[i] = ()
      let (text, _) = ctx.compute(i, true, doc.hidden(i), true, None)
      parts.push(text)
    }
  }
  if seen.length() > 0 {
    return {
      text: @model.normalize(parts.join(" ")),
      source: "aria-describedby",
      truncated: ctx.truncated,
    }
  }
  if doc.attr(index, "aria-description") is Some(text) {
    return {
      text: @model.normalize(text),
      source: "aria-description",
      truncated: false,
    }
  }
  let title = if compute(doc, index).source == "title" {
    ""
  } else {
    doc.attr(index, "title").unwrap_or("")
  }
  { text: @model.normalize(title), source: "title", truncated: false, }
}
