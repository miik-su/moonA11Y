///|
test "keyboard hints distinguish native custom disabled and negative tabindex" {
  let d = @parser.parse(
      "<button>Go</button><div role=button>x</div><div tabindex=2></div><button disabled tabindex=3>x</button><div role=button tabindex=-1>x</div><div tabindex=oops></div>",
    ).document
  assert_eq(@keyboard.check(d, "KEY001").length(), 1)
  assert_eq(@keyboard.check(d, "KEY002").length(), 1)
  assert_eq(@keyboard.check(d, "KEY004").length(), 1)
  assert_eq(@keyboard.check(d, "KEY005").length(), 1)
}
