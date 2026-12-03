///|
test "required roles follow native containers and effective explicit ownership" {
  let doc = @parser.parse(
      "<ul><li id=native role=listitem>Native</li></ul>" +
      "<div id=source role=listbox><div id=moved role=option aria-selected=true>Moved</div></div>" +
      "<div id=destination role=listbox aria-owns=moved></div>" +
      "<div id=orphan role=option>Orphan</div>" +
      "<div id=grouped role=listbox><div role=group><div role=option>Grouped</div></div></div>" +
      "<div id=empty role=listbox><div role=group></div><div role=option hidden>Hidden</div></div>" +
      "<div aria-busy=true><div id=loading role=listbox></div></div>" +
      "<table role=grid id=grid><tr role=row><th scope=row>Label</th></tr></table>" +
      "<select><option role=option>Native select</option></select>",
    ).document
  let issues = @aria.validate(doc)
  let contexts = issues
    .iter()
    .filter(i => i.rule_id == "ARIA007")
    .map(i => i.node)
    .collect()
  let missing = issues
    .iter()
    .filter(i => i.rule_id == "ARIA008")
    .map(i => i.node)
    .collect()
  assert_eq(contexts, [doc.by_id("orphan").unwrap()])
  assert_eq(missing, [doc.by_id("source").unwrap(), doc.by_id("empty").unwrap()])
}
