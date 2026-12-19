// fn_DateToJalali v2.0 — تبدیل تاریخ میلادی به شمسی بدون وابستگی به Culture
// خروجی پیش‌فرض: 1405/10/01 — با پارامتر Format می‌توان "record" برای رکورد [Year, Month, Day] گرفت
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (GregorianDate as any, optional Format as nullable text) as any =>
    let
        dt = if GregorianDate = null then null else Date.From(GregorianDate),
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
        y0 = Date.Year(dt) - 621,
        jy = if dt < Nowruz(y0) then y0 - 1 else y0,
        off = Duration.Days(dt - Nowruz(jy)),
        jm = if off < 186 then Number.IntegerDivide(off, 31) + 1 else Number.IntegerDivide(off - 186, 30) + 7,
        jd = if off < 186 then Number.Mod(off, 31) + 1 else Number.Mod(off - 186, 30) + 1,
        pad = (x) => Text.PadStart(Text.From(x), 2, "0"),
        result = if dt = null then null
                 else if Format = "record" then [Year = jy, Month = jm, Day = jd]
                 else Text.From(jy) & "/" & pad(jm) & "/" & pad(jd)
    in
        result,
    fnType = type function (GregorianDate as (type any meta [Documentation.FieldCaption = "تاریخ میلادی", Documentation.SampleValues = {"2026-12-19"}]),
                            optional Format as (type text meta [Documentation.FieldCaption = "قالب خروجی", Documentation.AllowedValues = {"text", "record"}])) as any
        meta [
            Documentation.Name = "fn_DateToJalali",
            Documentation.Description = "تبدیل تاریخ میلادی به شمسی بدون نیاز به تنظیمات فارسی ویندوز. Converts a date to Jalali (Persian) text.",
            Documentation.Category = "Date",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {[Description = "", Code = "fn_DateToJalali(#date(2026, 12, 19))", Result = """1405/09/28"""]}]
in
    Value.ReplaceType(fn, fnType)
