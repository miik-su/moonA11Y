///|
fn explicit_number(
  doc : @model.Document,
  index : Int32,
  key : String,
) -> Double? {
  doc
  .attr(index, key)
  .bind(v => {
    let number = @string.parse_double(v) catch { _ => return None }
    if number.is_finite() {
      Some(number)
    } else {
      None
    }
  })
}

///|
fn range_error(doc : @model.Document, index : Int32) -> String? {
  let lower = explicit_number(doc, index, "aria-valuemin")
  let upper = explicit_number(doc, index, "aria-valuemax")
  if lower is Some(minimum) && upper is Some(maximum) && minimum > maximum {
    return Some("aria-valuemin exceeds aria-valuemax")
  }
  guard explicit_number(doc, index, "aria-valuenow") is Some(current) else {
    return None
  }
  if lower is Some(minimum) && current < minimum {
    return Some("aria-valuenow is below aria-valuemin")
  }
  if upper is Some(maximum) && current > maximum {
    return Some("aria-valuenow exceeds aria-valuemax")
  }
  None
}
