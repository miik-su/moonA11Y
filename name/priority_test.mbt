///|
test "name priority table from author native and content sources" {
  let cases = [
    ("<button id=t aria-label='Save'>Wrong</button>", "Save"),
    ("<button id=t aria-label=' '>Save</button>", "Save"),
    (
      "<button id=t aria-labelledby=missing aria-label=Fallback></button>", "Fallback",
    ),
    (
      "<button id=t aria-labelledby=x aria-label=Fallback>Content</button><span id=x></span>",
      "Fallback",
    ),
    (
      "<button id=t aria-labelledby='x x'></button><span id=x>Once</span>", "Once",
    ),
    (
      "<button id=t aria-labelledby='missing x'></button><span id=x>Found</span>",
      "Found",
    ),
    (
      "<button id=t aria-labelledby='b a'></button><span id=a>A</span><span id=b>B</span>",
      "B A",
    ),
    (
      "<label for=t>First</label><label for=t>Second</label><input id=t>", "First Second",
    ),
    ("<label>Wrapped<input id=t></label>", "Wrapped"),
    ("<label>First only<input><input id=t title=Second></label>", "Second"),
    ("<label><input type=HIDDEN>Visible<input id=t></label>", "Visible"),
    (
      "<label for=t>Button label</label><button id=t>Content</button>", "Button label",
    ),
    ("<label for=other>Wrong<input id=t title=Fallback></label>", "Fallback"),
    ("<img id=t alt=Picture title=Wrong>", "Picture"),
    ("<img id=t aria-label=Author alt=Wrong>", "Author"),
    ("<input id=t type=submit>", "Submit"),
    ("<input id=t type=reset>", "Reset"),
    ("<input id=t type=button value=Go>", "Go"),
    ("<input id=t value='not a name' title=Hint>", "Hint"),
    ("<fieldset id=t><legend>Group</legend><input></fieldset>", "Group"),
    ("<button id=t hidden>Invisible</button>", ""),
    ("<div aria-hidden=true><button id=t>Invisible</button></div>", ""),
    (
      "<button id=t>Read <span aria-hidden=true>secret</span>me</button>", "Read me",
    ),
    ("<a id=t href=x><img alt=Home></a>", "Home"),
    ("<button id=t>😀 &amp; 中文</button>", "😀 & 中文"),
  ]
  for (html, expected) in cases {
    let doc = @parser.parse(html).document
    assert_eq(@name.compute(doc, doc.by_id("t").unwrap()).text, expected)
  }
}
