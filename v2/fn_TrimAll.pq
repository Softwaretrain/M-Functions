// fn_TrimAll v1.0 — تریم قوی: حذف همهٔ انواع فاصله و کاراکترهای نامرئی
// Text.Trim فقط ابتدا و انتهای متن را تمیز می‌کند و فاصله‌های تکراری وسط متن، فاصلهٔ نشکن (NBSP)،
// فاصلهٔ صفرعرض، علامت‌های جهت (RLM/LRM) و BOM را نمی‌شناسد. این تابع:
//   ۱. ۲۱ نوع فاصله و ۵ نوع شکستن خط (Space، Tab، NBSP، فاصلهٔ باریک، فاصلهٔ ایدئوگرافیک، U+2000..U+200A و…) را فاصلهٔ معمولی می‌کند
//   ۲. ۲۰ کاراکتر نامرئی (ZWSP، BOM، RLM، LRM، ALM، کنترل‌های جهت U+202A..U+202E و U+2066..U+2069، Soft hyphen، Word joiner) را حذف می‌کند
//   ۳. فاصله‌های پشت‌سرهم را یکی و ابتدا و انتها را تمیز می‌کند
//   ۴. نیم‌فاصله (ZWNJ) را داخل کلمه نگه می‌دارد ولی نیم‌فاصلهٔ تکراری و نیم‌فاصلهٔ کنار فاصله یا لبهٔ کلمه را حذف می‌کند
// پارامترها:
//   Mode (اختیاری): "normal" (پیش‌فرض) | "lines" (خط‌ها حفظ، خط خالی حذف) | "all" (حذف همهٔ فاصله‌ها؛ برای کد، شماره حساب، شبا)
//   ZWNJ (اختیاری): "keep" (پیش‌فرض) | "space" (نیم‌فاصله ← فاصله) | "remove" (حذف نیم‌فاصله)
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    Ch = (l as list) as list => List.Transform(l, Character.FromNumber),
    // فاصله‌ها (به‌جز خط جدید)
    Spaces = Ch({9, 11, 12, 32, 160, 5760, 6158} & {8192..8202} & {8239, 8287, 12288}),
    // شکستن خط
    Breaks = Ch({10, 13, 133, 8232, 8233}),
    // نامرئی‌ها: Soft hyphen، ALM، ZWSP، LRM، RLM، کنترل‌های جهت، Word joiner و…، BOM
    Invisible = Ch({173, 1564, 8203, 8206, 8207} & {8234..8238} & {8288..8292} & {8294..8297} & {65279}),
    ZW = Character.FromNumber(8204),
    AllSpaces = Text.Combine(Spaces & Breaks),
    LineSpaces = Text.Combine(Spaces),
    // تمیز کردن نیم‌فاصله در هر کلمه: حذف تکراری و لبه‌ها
    FixZW = (w as text, z as text) as text =>
        if not Text.Contains(w, ZW) then w
        else if z = "remove" then Text.Remove(w, {ZW})
        else Text.Combine(List.Select(Text.Split(w, ZW), each _ <> ""), if z = "space" then " " else ZW),
    Words = (t as text, seps as text, z as text) as list =>
        List.Select(List.Transform(Text.SplitAny(t, seps), each FixZW(_, z)), each _ <> ""),
    fn = (input as any, optional Mode as nullable text, optional ZWNJ as nullable text) as any =>
    let
        m = Text.Lower(if Mode = null then "normal" else Mode),
        z = Text.Lower(if ZWNJ = null then "keep" else ZWNJ),
        t0 = if input = null then null else if input is text then input else Text.From(input),
        t1 = if t0 = null then null else Text.Remove(t0, Invisible),
        out =
            if t1 = null then null
            else if m = "all" then Text.Remove(t1, Spaces & Breaks & {ZW})
            else if m = "lines" then
                Text.Combine(
                    List.Select(
                        List.Transform(Text.SplitAny(Text.Replace(t1, "#(cr)#(lf)", "#(lf)"), Text.Combine(Breaks)),
                            each Text.Combine(Words(_, LineSpaces, z), " ")),
                        each _ <> ""),
                    "#(lf)")
            else Text.Combine(Words(t1, AllSpaces, z), " ")
    in
        if input is text or input = null then out else if out = t0 then input else out,
    FunctionType = type function (
            input as (type any meta [Documentation.FieldCaption = "متن", Documentation.SampleValues = {"  شرکت#(00A0)#(00A0)نمونه​  "}]),
            optional Mode as (type text meta [Documentation.FieldCaption = "حالت", Documentation.AllowedValues = {"normal", "lines", "all"}]),
            optional ZWNJ as (type text meta [Documentation.FieldCaption = "نیم‌فاصله", Documentation.AllowedValues = {"keep", "space", "remove"}])
        ) as any
        meta [
            Documentation.Name = "fn_TrimAll",
            Documentation.Description = "تریم قوی: همهٔ انواع فاصله (NBSP، Tab، فاصلهٔ باریک و…) را یکی می‌کند، نامرئی‌ها (ZWSP، BOM، RLM/LRM) را حذف می‌کند و نیم‌فاصله را هوشمند تمیز می‌کند. Strong trim for every kind of Unicode space and invisible character.",
            Documentation.Category = "Text",
            Documentation.Version = "1.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {
                [Description = "فاصلهٔ نشکن و تکراری", Code = "fn_TrimAll(""  علی#(00A0)#(00A0) رضایی  "")", Result = """علی رضایی"""],
                [Description = "حذف همهٔ فاصله‌ها (شماره حساب)", Code = "fn_TrimAll(""IR 12 3456#(00A0)78"", ""all"")", Result = """IR12345678"""],
                [Description = "متن چندخطی", Code = "fn_TrimAll(""  خط  اول #(lf)#(lf)  خط دوم "", ""lines"")", Result = """خط اول#(lf)خط دوم"""],
                [Description = "همهٔ ستون‌های متنی جدول", Code = "Table.TransformColumns(Source, {}, each fn_TrimAll(_))", Result = "جدول تمیز"]}]
in
    Value.ReplaceType(fn, FunctionType)
