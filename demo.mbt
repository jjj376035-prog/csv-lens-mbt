///|
fn main {
  let schema = ["编号", "金额", "备注"]
  let plan = compare_headers(schema, ["金额", "备注", "编号"])
  match align_row(plan, 3, ["12.30", "A,B", "0007"]) {
    Some(r) => println("编号=\{r[0]} 金额=\{r[1]} 备注=\{r[2]}")
    None => abort("unexpected rejection")
  }
  match compare_headers(schema, ["编号", "数量", "备注"]) {
    Changed(m, n) => println("阻止合并：缺少\{m[0]}，新增\{n[0]}")
    _ => abort("unexpected schema")
  }
  match compare_headers(schema, ["编号", " 金额 ", "金额"]) {
    Invalid(_, idx, reason) => println("阻止合并：第\{idx + 1}列 \{reason}")
    _ => abort("unexpected duplicate")
  }
}
