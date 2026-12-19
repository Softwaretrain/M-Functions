// fn_PersianToEnglishNumber v2.1 — تبدیل ارقام فارسی و عربی به عدد، متن یا تاریخ قابل محاسبه
// نسبت به v1:
//   • جدول کمکی TranslationTable لازم نیست؛ نقشهٔ ۲۲ کاراکتری داخل تابع است (۰-۹ فارسی، ٠-٩ عربی، ممیز «٫» و جداکنندهٔ «٬»)
//   • به‌جای ۲۲ بار Text.Replace روی کل متن، متن یک بار پیمایش می‌شود (Record lookup) و اگر هیچ رقم فارسی/عربی نداشته باشد دست‌نخورده برمی‌گردد
//   • پارامتر اختیاری Output: "text" (پیش‌فرض) | "number" (حذف جداکنندهٔ هزارگان، ممیز فارسی = نقطه) | "date" (تاریخ شمسی متنی ← تاریخ میلادی)
//   • null و مقدار عددی بدون خطا؛ ورودی غیرقابل تبدیل در حالت number/date به null تبدیل می‌شود (نه Error)
//   • سازگار با v2.0: اگر به‌جای "number" مقدار true بدهید همان خروجی عددی را می‌گیرد
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    // نقشهٔ ثابت؛ یک بار ساخته می‌شود نه برای هر سلول
    Src = List.Transform({1776..1785} & {1632..1641} & {1643, 1644, 1548}, Character.FromNumber),
    Dst = List.Transform({48..57} & {48..57} & {46, 44, 44}, Character.FromNumber),
    Map = Record.FromList(Dst, Src),
    fn = (input as any, optional Output as any) as any =>
    let
        mode = if Output = true then "number" else if Output = null or Output = false then "text" else Text.Lower(Text.From(Output)),
        txt = if input = null then null else if input is text then input else Text.From(input, "en-US"),
        // اگر حتی یک کاراکتر فارسی/عربی نباشد، همان متن (سریع‌ترین مسیر)
        en = if txt = null then null
             else if Text.Remove(txt, Src) = txt then txt
             else Text.Combine(List.Transform(Text.ToList(txt), each Record.FieldOrDefault(Map, _, _))),
        num = (t as text) => try Number.From(Text.Remove(t, {",", " ", Character.FromNumber(160), Character.FromNumber(8239)}), "en-US") otherwise null,
        dt = (t as text) =>
            let p = Text.SplitAny(Text.Trim(t), "/-. "),
                ok = List.Count(p) = 3,
                ymd = ok and Text.Length(p{0}) = 4,
                y = if ymd then p{0} else p{2},
                s = y & "/" & Text.PadStart(p{1}, 2, "0") & "/" & Text.PadStart(if ymd then p{2} else p{0}, 2, "0")
            in if ok then try Date.FromText(s, [Format = "yyyy/MM/dd", Culture = "fa-IR"]) otherwise null else null,
        result = if en = null then null
                 else if mode = "number" then num(en)
                 else if mode = "date" then dt(en)
                 else en
    in
        result,
    FunctionType = type function (
            input as (type any meta [Documentation.FieldCaption = "متن، عدد یا تاریخ فارسی", Documentation.SampleValues = {"۱٬۲۵۰٫۵"}]),
            optional Output as (type text meta [Documentation.FieldCaption = "نوع خروجی", Documentation.AllowedValues = {"text", "number", "date"}])
        ) as any
        meta [
            Documentation.Name = "fn_PersianToEnglishNumber",
            Documentation.Description = "تبدیل ارقام فارسی و عربی به انگلیسی و در صورت نیاز به عدد یا تاریخ میلادی؛ بدون جدول کمکی. Converts Persian/Arabic digits to Latin digits, numbers or dates.",
            Documentation.Category = "Text",
            Documentation.Version = "2.1",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {
                [Description = "متن", Code = "fn_PersianToEnglishNumber(""۱۲۳فاکتور"")", Result = """123فاکتور"""],
                [Description = "عدد با جداکننده و ممیز فارسی", Code = "fn_PersianToEnglishNumber(""١٬٠٣٩٬٥٣٨٫٥"", ""number"")", Result = "1039538.5"],
                [Description = "تاریخ شمسی روز/ماه/سال", Code = "fn_PersianToEnglishNumber(""٠١/٠٥/١٣٩٨"", ""date"")", Result = "#date(2019, 7, 23)"],
                [Description = "همهٔ ستون‌های یک جدول", Code = "Table.TransformColumns(Source, {}, each fn_PersianToEnglishNumber(_))", Result = "جدول با ارقام انگلیسی"]}]
in
    Value.ReplaceType(fn, FunctionType)
