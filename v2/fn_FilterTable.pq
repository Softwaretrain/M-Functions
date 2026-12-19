// fn_FilterTable v2.0 — فیلتر یک جدول با چند لیست معیار (ردیف‌هایی که بیشترین تطابق را دارند)
// چالش PQC04: https://www.youtube.com/watch?v=KW8UPneUgxg
// تغییرات نسبت به v1: لیست‌های معیار یک بار بافر می‌شوند (نه در هر ردیف) → در جدول‌های بزرگ بسیار سریع‌تر؛
// مقایسهٔ متنی بدون حساسیت به حروف کوچک/بزرگ برای عدد و متن بدون خطا؛ مقادیر خالی معیار نادیده گرفته می‌شوند
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (tbl as table, filterTbl as table) as table =>
    let
        cols = Table.ColumnNames(filterTbl),
        idx = List.Buffer({0..List.Count(cols) - 1}),
        crit = List.Buffer(List.Transform(cols, (c) =>
                    List.Buffer(List.Transform(List.RemoveNulls(Table.Column(filterTbl, c)), each Text.Upper(Text.From(_)))))),
        scored = Table.AddColumn(tbl, "__score", (r) =>
                    List.Sum(List.Transform(idx, (i) =>
                        let v = Record.Field(r, cols{i})
                        in if v <> null and List.Contains(crit{i}, Text.Upper(Text.From(v))) then 1 else 0)), Int64.Type),
        best = List.Max(scored[__score])
    in
        Table.RemoveColumns(Table.SelectRows(scored, each [__score] = best), "__score")
in
    fn
