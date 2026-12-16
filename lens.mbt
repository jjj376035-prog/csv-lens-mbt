///|
/// Source indices are zero-based. A missing field is never silently filled.
pub(all) enum Drift {
  Aligned
  Reorder(Array[Int])
  Changed(Array[String], Array[String])
  Invalid(String, Int, String)
} derive(Eq)

///|
fn key(raw : String, index : Int) -> String {
  let s = if index == 0 && raw.has_prefix("\u{feff}") {
    raw[1:].to_owned()
  } else { raw }
  s.trim().to_owned()
}

///|
/// Compare two parsed headers. Ignore boundary whitespace and a leading BOM only.
/// Explicitly reject ambiguity before deriving an index permutation.
pub fn compare_headers(expected : Array[String], actual : Array[String]) -> Drift {
  let left : Map[String, Int] = {}
  let right : Map[String, Int] = {}
  for phase = 0; phase < 2; phase = phase + 1 {
    let (headers, indexes, label) = if phase == 0 {
      (expected, left, "baseline")
    } else { (actual, right, "incoming") }
    if headers.is_empty() { return Invalid(label, 0, "no columns") }
    for i, raw in headers {
      let name = key(raw, i)
      if name.is_empty() { return Invalid(label, i, "blank") }
      if indexes.contains(name) { return Invalid(label, i, "duplicate: " + name) }
      indexes[name] = i
    }
  }
  let missing = []
  let added = []
  let order = []
  let mut moved = false
  for i, raw in expected {
    let name = key(raw, i)
    match right.get(name) {
      None => missing.push(name)
      Some(j) => { order.push(j); if i != j { moved = true } }
    }
  }
  for i, raw in actual {
    let name = key(raw, i)
    if !left.contains(name) { added.push(name) }
  }
  if !missing.is_empty() || !added.is_empty() { Changed(missing, added) }
  else if moved { Reorder(order) } else { Aligned }
}

///|
/// Apply only a verified bijection. Return None on schema or width problems.
pub fn align_row(plan : Drift, width : Int, row : Array[String]) -> Array[String]? {
  if width <= 0 || row.length() != width { return None }
  match plan {
    Aligned => Some(row.copy())
    Reorder(indices) => {
      if indices.length() != width { return None }
      let seen = Array::make(width, false)
      let out = []
      for idx in indices {
        if idx < 0 || idx >= width || seen[idx] { return None }
        seen[idx] = true
        out.push(row[idx])
      }
      Some(out)
    }
    _ => None
  }
}
