///|
fn permutations(a : Array[String], pos : Int) -> Int {
  if pos == a.length() {
    let base = ["编号", "金额", "日期", "类别", "备注", "来源"]
    let values = ["0007", "12.30", "2026-12-16", "", "x,y", "甲"]
    let data = a.map(fn(name) { values[base.search(name).unwrap()] })
    let original = data.copy()
    let plan = compare_headers(base, a)
    if align_row(plan, 6, data) != Some(values) || data != original { abort("order") }
    return 1
  }
  let mut n = 0
  for i = pos; i < a.length(); i = i + 1 {
    let b = a.copy()
    b[pos] = a[i]
    b[i] = a[pos]
    n = n + permutations(b, pos + 1)
  }
  n
}

///|
fn main {
  let checks = [
    compare_headers(["ID"], ["\u{feff}ID "]) == Aligned,
    compare_headers(["ID"], ["id"]) == Changed(["ID"], ["id"]),
    compare_headers(["A","B"], ["B","D","C"]) == Changed(["A"], ["D","C"]),
    compare_headers(["A", " A"], ["A"]) == Invalid("baseline",1,"duplicate: A"),
    compare_headers(["A"], ["A"," "]) == Invalid("incoming",1,"blank"),
    compare_headers([], ["X"]) == Invalid("baseline",0,"no columns"),
    align_row(Aligned, 2, ["a"]) == None,
    align_row(Reorder([0,0]), 2, ["a","b"]) == None,
    align_row(Reorder([1,-1]), 2, ["a","b"]) == None,
    align_row(Reorder([0,2]), 2, ["a","b"]) == None,
    align_row(Changed(["A"],["B"]), 1, ["X"]) == None,
    align_row(Invalid("incoming",0,"blank"), 1, ["X"]) == None,
  ]
  for i, ok in checks { if !ok { abort("failed at \{i}") } }
  let n = permutations(["编号","金额","日期","类别","备注","来源"],0)
  if n != 720 { abort("permutation count") }
  println("PASS: \{n} permutations + \{checks.length()} edge cases")
}
