// fn_JalaliToDate v2.0 — تبدیل تاریخ شمسی (متنی) به تاریخ میلادی، بدون وابستگی به Culture فارسی ویندوز
// الگوریتم: محاسبهٔ دقیق نوروز هر سال با جدول کبیسهٔ ۳۳ساله (روش jalaali) — آزمایش‌شده برای سال‌های ۱۲۰۰ تا ۱۶۰۰ با صفر خطا
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (JalaliDate as any) as nullable date =>
    let
        // تبدیل ارقام فارسی/عربی به لاتین و جداسازی سال، ماه، روز با هر جداکننده‌ای (/ - . فاصله)
        raw = if JalaliDate = null then null else Text.From(JalaliDate),
        latin = if raw = null then null else List.Accumulate(
                    List.Zip({List.Transform({1776..1785} & {1632..1641}, Character.FromNumber),
                              List.Transform({48..57} & {48..57}, Character.FromNumber)}),
                    raw, (s, p) => Text.Replace(s, p{0}, p{1})),
        parts = if latin = null then {} else List.Select(Text.SplitAny(latin, "/-. "), each _ <> ""),
        compact = List.Count(parts) = 1 and Text.Length(parts{0}) = 8,   // 14051001
        jy = Number.From(if compact then Text.Start(parts{0}, 4) else parts{0}),
        jm = Number.From(if compact then Text.Middle(parts{0}, 4, 2) else parts{1}),
        jd = Number.From(if compact then Text.End(parts{0}, 2) else parts{2}),
        Nowruz = (y as number) as date =>
            let
                Breaks = {-61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181, 1210, 1635, 2060, 2097, 2192, 2262, 2324, 2394, 2456, 3178},
                div = (a, b) => Number.IntegerDivide(a, b),
                st = List.Accumulate(List.Skip(Breaks), [leapJ = -14, jp = -61, jump = 0, done = false],
                        (s, jm2) => if s[done] then s
                                    else if y < jm2 then s & [jump = jm2 - s[jp], done = true]
                                    else [leapJ = s[leapJ] + div(jm2 - s[jp], 33) * 8 + div(Number.Mod(jm2 - s[jp], 33), 4),
                                          jp = jm2, jump = jm2 - s[jp], done = false]),
                n = y - st[jp],
                leapJ = st[leapJ] + div(n, 33) * 8 + div(Number.Mod(n, 33) + 3, 4)
                        + (if Number.Mod(st[jump], 33) = 4 and st[jump] - n = 4 then 1 else 0),
                gy = y + 621,
                leapG = div(gy, 4) - div((div(gy, 100) + 1) * 3, 4) - 150,
                march = 20 + leapJ - leapG
            in
                Date.AddDays(#date(gy, 3, 1), march - 1),
        start = Nowruz(jy),
        monthLen = if jm <= 6 then 31 else if jm <= 11 then 30
                   else Duration.Days(Nowruz(jy + 1) - start) - 336,
        valid = jm >= 1 and jm <= 12 and jd >= 1 and jd <= monthLen,
        result = if raw = null or raw = "" then null
                 else if not valid then error Error.Record("Invalid Jalali date", "تاریخ شمسی نامعتبر است: " & raw)
                 else Date.AddDays(start, (jm - 1) * 31 - (if jm > 7 then jm - 7 else 0) + jd - 1)
    in
        result,
    fnType = type function (JalaliDate as (type any meta [
                Documentation.FieldCaption = "تاریخ شمسی",
                Documentation.FieldDescription = "مثل 1405/10/01 یا ۱۴۰۵-۱۰-۰۱ یا 14051001",
                Documentation.SampleValues = {"1405/10/01"}])) as date
        meta [
            Documentation.Name = "fn_JalaliToDate",
            Documentation.Description = "تبدیل تاریخ شمسی به میلادی بدون نیاز به تنظیمات فارسی ویندوز. Converts a Jalali (Persian) date text to a date.",
            Documentation.Category = "Date",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {[Description = "نوروز ۱۴۰۵", Code = "fn_JalaliToDate(""1405/01/01"")", Result = "#date(2026, 3, 21)"],
                                      [Description = "ارقام فارسی و خط تیره", Code = "fn_JalaliToDate(""۱۴۰۳-۱۲-۳۰"")", Result = "#date(2025, 3, 20)"]}]
in
    Value.ReplaceType(fn, fnType)
