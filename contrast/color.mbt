///|
#derive(Debug, Eq)
pub struct Color {
  r : Int32
  g : Int32
  b : Int32
}

///|
#derive(Debug)
pub(all) suberror ColorError {
  InvalidColor(String)
}

///|
pub fn Color::rgb(r : Int32, g : Int32, b : Int32) -> Color raise ColorError {
  guard r >= 0 && r <= 255 && g >= 0 && g <= 255 && b >= 0 && b <= 255 else {
    raise InvalidColor("RGB channels must be 0..255")
  }
  { r, g, b, }
}

///|
/// Opaque #rgb, #rrggbb and integer rgb(r,g,b); no CSS cascade or alpha.
pub fn parse(value : String) -> Color raise ColorError {
  let s = @model.normalize(value).to_lower()
  if s.has_prefix("#") {
    let hex = s[1:].to_owned()
    guard (hex.length() == 3 || hex.length() == 6) &&
      hex.iter().all(c => (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')) else {
      raise InvalidColor(value)
    }
    let step = if hex.length() == 3 { 1 } else { 2 }
    let scale = if step == 1 { 17 } else { 1 }
    let channels : Array[Int32] = []
    for i in 0..<3 {
      let channel = @string.parse_int(hex[i * step:(i + 1) * step], radix=16) catch {
        _ => raise InvalidColor(value)
      }
      channels.push(channel * scale)
    }
    return Color::rgb(channels[0], channels[1], channels[2])
  }
  if s.has_prefix("rgb(") && s.has_suffix(")") {
    let parts = s[4:s.length() - 1]
      .to_owned()
      .split(",")
      .map(p => @model.normalize(p.to_owned()))
      .collect()
    guard parts.length() == 3 else { raise InvalidColor(value) }
    let channels : Array[Int32] = []
    for part in parts {
      guard part != "" && part.iter().all(c => c >= '0' && c <= '9') else {
        raise InvalidColor(value)
      }
      channels.push(
        @string.parse_int(part) catch {
          _ => raise InvalidColor(value)
        },
      )
    }
    return Color::rgb(channels[0], channels[1], channels[2])
  }
  raise InvalidColor(value)
}

///|
fn linear(channel : Int32) -> Double {
  let c = channel.to_double() / 255.0
  if c <= 0.04045 {
    c / 12.92
  } else {
    @math.pow((c + 0.055) / 1.055, 2.4)
  }
}

///|
pub fn Color::luminance(self : Color) -> Double {
  0.2126 * linear(self.r) + 0.7152 * linear(self.g) + 0.0722 * linear(self.b)
}

///|
pub fn ratio(foreground : Color, background : Color) -> Double {
  let a = foreground.luminance()
  let b = background.luminance()
  (a.max(b) + 0.05) / (a.min(b) + 0.05)
}

///|
pub fn passes(
  ratio : Double,
  aaa~ : Bool = false,
  large~ : Bool = false,
) -> Bool {
  let threshold = if aaa {
    if large {
      4.5
    } else {
      7.0
    }
  } else if large {
    3.0
  } else {
    4.5
  }
  ratio.is_finite() && ratio >= threshold && ratio <= 21.00000001
}
