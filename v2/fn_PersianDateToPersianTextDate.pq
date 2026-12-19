// fn_PersianDateToText v2.0 — تبدیل تاریخ شمسی به حروف (مثلاً «بیست و پنج فروردین هزار و سیصد و شصت و هفت»)
// تغییرات نسبت به v1: نوع خروجی درست (text)، پذیرش ارقام فارسی، جداکننده‌های / - . ، ماه و روز یک‌رقمی (1405/1/5)،
// رفع خطای سال‌هایی مثل ۱۴۰۰ و ۱۳۰۰ (صفرهای میانی)، اختیار «ام» برای روز (بیست و پنجم)
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (PersianDate as any, optional Ordinal as nullable logical) as nullable text =>
    let
        latin = List.Accumulate(
                    List.Zip({List.Transform({1776..1785} & {1632..1641}, Character.FromNumber),
                              List.Transform({48..57} & {48..57}, Character.FromNumber)}),
                    Text.From(PersianDate), (s, p) => Text.Replace(s, p{0}, p{1})),
        p = List.Transform(List.Select(Text.SplitAny(latin, "/-. "), each _ <> ""), Number.From),
        Months = {"فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور", "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"},
        Hundreds = {"", "صد", "دویست", "سیصد", "چهارصد", "پانصد", "ششصد", "هفتصد", "هشتصد", "نهصد"},
        Tens = {"", "", "بیست", "سی", "چهل", "پنجاه", "شصت", "هفتاد", "هشتاد", "نود"},
        Teens = {"ده", "یازده", "دوازده", "سیزده", "چهارده", "پانزده", "شانزده", "هفده", "هجده", "نوزده"},
        Ones = {"", "یک", "دو", "سه", "چهار", "پنج", "شش", "هفت", "هشت", "نه"},
        Three = (x) =>
            let h = Number.IntegerDivide(x, 100), t = Number.IntegerDivide(Number.Mod(x, 100), 10), o = Number.Mod(x, 10)
            in Text.Combine(List.Select({Hundreds{h}, if t = 1 then Teens{o} else Tens{t}, if t = 1 then "" else Ones{o}}, each _ <> ""), " و "),
        Words = (x) =>
            let th = Number.IntegerDivide(x, 1000), r = Number.Mod(x, 1000)
            in Text.Combine(List.Select({if th = 0 then "" else if th = 1 then "هزار" else Three(th) & " هزار", Three(r)}, each _ <> ""), " و "),
        OrdinalOf = (w) => if w = "سه" then "سوم" else if Text.EndsWith(w, " سه") then Text.Start(w, Text.Length(w) - 2) & "سوم"
                           else if w = "یک" then "یکم" else if Text.EndsWith(w, "ی") then w & "‌ام" else w & "م",
        ok = List.Count(p) = 3 and p{1} >= 1 and p{1} <= 12 and p{2} >= 1 and p{2} <= 31,
        dayWords = if Ordinal = true then OrdinalOf(Words(p{2})) else Words(p{2})
    in
        if PersianDate = null then null
        else if not ok then error "fn_PersianDateToText: تاریخ نامعتبر است"
        else dayWords & " " & Months{p{1} - 1} & " " & Words(p{0}),
    FunctionType = type function (
            PersianDate as (type text meta [Documentation.FieldCaption = "تاریخ شمسی", Documentation.SampleValues = {"1367/01/25"}]),
            optional Ordinal as (type logical meta [Documentation.FieldCaption = "روز به‌صورت ترتیبی (بیست و پنجم)؟", Documentation.AllowedValues = {true, false}])
        ) as text
        meta [
            Documentation.Name = "fn_PersianDateToText",
            Documentation.Description = "تبدیل تاریخ شمسی به حروف. Converts a Jalali date to Persian words.",
            Documentation.Category = "Text",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {
                [Description = "", Code = "fn_PersianDateToText(""1367/01/25"")", Result = """بیست و پنج فروردین هزار و سیصد و شصت و هفت"""],
                [Description = "ترتیبی", Code = "fn_PersianDateToText(""۱۴۰۵/۹/۳"", true)", Result = """سوم آذر هزار و چهارصد و پنج"""]}]
in
    Value.ReplaceType(fn, FunctionType)
