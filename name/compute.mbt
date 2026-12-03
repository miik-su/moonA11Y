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
    let seen : Array[Int32] = []
    for id in @model.tokens(refs) {
      if self.doc.by_id(id) is Some(target) && !seen.contains(target) {
        seen.push(target)
        // Self reference can use aria-label/content, but cannot recurse labelledby.
        let (text, _) = if target == i {
          self.calculate(i, n, true, include_hidden, true, excluded)
        } else {
          self.compute(target, true, self.doc.hidden(target), true, excluded)
        }
        parts.push(text)
      }
    }
    if seen.length() > 0 {
      return (@model.normalize(parts.join(" ")), "aria-labelledby")
    }
  }
  if self.doc.attr(i, "aria-label") is Some(label) &&
    @model.normalize(label) != "" {
    return (@model.normalize(label), "aria-label")
  }
  if n.tag == "img" ||
    (n.tag == "input" && self.doc.attr(i, "type") == Some("image")) {
    if self.doc.attr(i, "alt") is Some(alt) {
      return (@model.normalize(alt), "alt")
    }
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
    if n.tag == "input" {
      let typ = self.doc.attr(i, "type").unwrap_or("text").to_lower()
      if typ == "submit" || typ == "reset" || typ == "button" {
        let fallback = if typ == "submit" {
          "Submit"
        } else if typ == "reset" {
          "Reset"
        } else {
          ""
        }
        return (self.doc.attr(i, "value").unwrap_or(fallback), "value")
      }
    }
  }
  if n.tag == "fieldset" {
    for child in self.doc.children(i) {
      if self.doc.node(child).unwrap().tag == "legend" {
        let (text, _) = self.compute(
          child, referenced, include_hidden, true, excluded,
        )
        return (text, "legend")
      }
    }
  }
  let role = @semantic.role(self.doc, i).unwrap_or("")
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
  if self.doc.attr(i, "title") is Some(title) {
    return (@model.normalize(title), "title")
  }
  ("", "none")
}

///|
/// Static subset of AccName 1.2; truncated results require manual review.
pub fn compute(doc : @model.Document, index : Int32) -> Name {
  let ctx = Context::{ doc, path: [], budget: 40000, truncated: false, }
  let (text, source) = ctx.compute(index, false, false, false, None)
  { text: @model.normalize(text), source, truncated: ctx.truncated, }
}

///|
pub fn description(doc : @model.Document, index : Int32) -> Name {
  let ctx = Context::{ doc, path: [], budget: 40000, truncated: false, }
  let refs = @model.tokens(doc.attr(index, "aria-describedby").unwrap_or(""))
  let parts : Array[String] = []
  let seen : Array[Int32] = []
  for id in refs {
    if doc.by_id(id) is Some(i) && !seen.contains(i) {
      seen.push(i)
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
