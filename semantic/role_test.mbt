///|
test "role fallback excludes abstract roles" {
  assert_eq(@semantic.explicit_role("unknown command button"), Some("button"))
  assert_false(@semantic.valid_role("widget"))
  assert_true(@semantic.valid_role("switch"))
}
