///|
test "WCAG black white symmetry thresholds and invalid inputs" {
  let black = @contrast.parse("#000")
  let white = @contrast.parse("rgb(255, 255, 255)")
  assert_true((@contrast.ratio(black, white) - 21.0).abs() < 0.000001)
  assert_eq(@contrast.ratio(black, black), 1.0)
  assert_eq(@contrast.ratio(black, white), @contrast.ratio(white, black))
  assert_true(@contrast.passes(4.5))
  assert_false(@contrast.passes(4.4999))
  assert_true(@contrast.passes(3.0, large=true))
  assert_false(@contrast.passes(6.99, aaa=true))
  for
    value in ["#ggg", "#ffff", "rgb(256,0,0)", "rgba(0,0,0,0.5)", "rgb(-1,0,0)"] {
    assert_true(
      try {
        let _ = @contrast.parse(value)
        false
      } catch {
        _ => true
      },
    )
  }
}
