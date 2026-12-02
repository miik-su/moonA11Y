///|
fn html_check(doc : @model.Document, id : String) -> Array[@engine.Diagnostic] {
  let out : Array[@engine.Diagnostic] = []
  let ids : Map[String, Int32] = Map([])
  let mut last_heading = 0
  let mut has_h1 = false
  let mut html = -1
  for i in 0..<doc.length() {
    let n = doc.node(i).unwrap()
    if n.tag == "html" {
      html = i
    }
    if n.tag == "h1" && !doc.hidden(i) {
      has_h1 = true
    }
    let hidden = doc.hidden(i)
    let problem = match id {
      "HTML001" =>
        if !hidden &&
          n.tag == "img" &&
          doc.attr(i, "alt") is None &&
          @name.compute(doc, i).text == "" &&
          @semantic.role(doc, i) != Some("presentation") &&
          @semantic.role(doc, i) != Some("none") {
          "Image has no alternative text"
        } else {
          ""
        }
      "HTML002" =>
        if !hidden &&
          n.tag == "img" &&
          doc.attr(i, "alt") == Some("") &&
          (
            doc.attr(i, "tabindex") is Some(_) ||
            doc.attr(i, "role") == Some("img")
          ) {
          "Empty alt conflicts with focus or explicit image role; review intent"
        } else {
          ""
        }
      "HTML003" => {
        let level = match n.tag {
          "h1" => 1
          "h2" => 2
          "h3" => 3
          "h4" => 4
          "h5" => 5
          "h6" => 6
          _ => 0
        }
        if level > 0 && !hidden {
          let jump = last_heading > 0 && level > last_heading + 1
          last_heading = level
          if jump {
            "Heading level jumps; review document outline"
          } else {
            ""
          }
        } else {
          ""
        }
      }
      "HTML005" | "HTML006" | "HTML007" => {
        let role = @semantic.role(doc, i)
        let applies = if id == "HTML005" {
          role == Some("link")
        } else if id == "HTML006" {
          role == Some("button")
        } else {
          n.tag == "select" ||
          n.tag == "textarea" ||
          (
            n.tag == "input" &&
            !["hidden", "button", "submit", "reset", "image"].contains(
              doc.attr(i, "type").unwrap_or("text").to_lower(),
            )
          )
        }
        if applies && !hidden {
          let name = @name.compute(doc, i)
          if name.truncated {
            "Name computation reached resource limit; manual review required"
          } else if name.text == "" {
            "Element has no accessible name"
          } else {
            ""
          }
        } else {
          ""
        }
      }
      "HTML008" =>
        if doc.attr(i, "id") is Some(value) && value != "" {
          if ids.contains(value) {
            "Duplicate ID: " + value
          } else {
            ids[value] = i
            ""
          }
        } else {
          ""
        }
      "HTML009" =>
        if !hidden && @semantic.native_focusable(doc, i) {
          let mut nested = false
          for p = n.parent; p is Some(j); {
            if @semantic.native_focusable(doc, j) {
              nested = true
              break
            }
            continue doc.node(j).bind(x => x.parent)
          }
          if nested {
            "Interactive element nested inside another interactive element"
          } else {
            ""
          }
        } else {
          ""
        }
      "HTML010" =>
        if n.tag == "html" &&
          @model.normalize(doc.attr(i, "lang").unwrap_or("")) == "" {
          "Page has no language declaration"
        } else {
          ""
        }
      _ => ""
    }
    if problem != "" {
      out.push({ node: i, message: problem, })
    }
  }
  if id == "HTML004" && html >= 0 && !has_h1 {
    out.push({
      node: html,
      message: "No visible h1; review whether a page title is needed",
    })
  }
  out
}

///|
pub fn register_html(registry : @engine.Registry) -> Unit {
  let definitions = [
    (
      "HTML001",
      "Image alternative",
      @engine.Error,
      "1.1.1",
      "Supply an appropriate text alternative or mark a decorative image.",
    ),
    (
      "HTML002",
      "Decorative image intent",
      @engine.Warning,
      "manual review",
      "Check that empty alt is intentional and remove conflicting semantics.",
    ),
    (
      "HTML003",
      "Heading sequence",
      @engine.Warning,
      "best practice",
      "Review heading hierarchy; a jump alone is not proof of a WCAG failure.",
    ),
    (
      "HTML004",
      "Page heading",
      @engine.Info,
      "best practice",
      "Consider an h1 describing the page.",
    ),
    (
      "HTML005",
      "Link name",
      @engine.Error,
      "2.4.4",
      "Give the link an accessible name describing its purpose.",
    ),
    (
      "HTML006",
      "Button name",
      @engine.Error,
      "4.1.2",
      "Give the button an accessible name.",
    ),
    (
      "HTML007",
      "Form control name",
      @engine.Error,
      "4.1.2",
      "Associate a label or another supported name source.",
    ),
    (
      "HTML008",
      "Unique ID",
      @engine.Warning,
      "HTML structure",
      "Make IDs unique and update references.",
    ),
    (
      "HTML009",
      "Nested interaction",
      @engine.Warning,
      "HTML structure",
      "Separate nested interactive controls.",
    ),
    (
      "HTML010",
      "Page language",
      @engine.Error,
      "3.1.1",
      "Set the html lang attribute to the document language.",
    ),
  ]
  for (id, title, severity, standard, recommendation) in definitions {
    let _ = registry.register({
      id,
      title,
      severity,
      standard,
      recommendation,
      applicability: "Static HTML DOM; HTML004 and HTML010 apply to documents",
      check: doc => html_check(doc, id),
    })
  }
}
