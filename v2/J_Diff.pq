// J_Diff v2.0 — اختلاف دقیق دو تاریخ شمسی به سال، ماه و روز (+ تعداد کل روزها)
// تغییرات نسبت به v1: محاسبهٔ دقیق با طول واقعی ماه‌ها (۳۱/۳۰/۲۹ یا ۳۰ اسفند کبیسه) به‌جای تقریب ۳۶۰/۳۰ روزه؛
// بدون وابستگی به Culture فارسی؛ پذیرش ارقام فارسی و جداکننده‌های / - . ؛ خروجی عددی (نه متنی)
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (StartDate as any, optional EndDate as any, optional IncludeEnd as nullable logical) as record =>
    let
        ToParts = (v) =>
            let
                latin = List.Accumulate(
                    List.Zip({List.Transform({1776..1785} & {1632..1641}, Character.FromNumber),
                              List.Transform({48..57} & {48..57}, Character.FromNumber)}),
                    Text.From(v), (s, p) => Text.Replace(s, p{0}, p{1})),
                p = List.Select(Text.SplitAny(latin, "/-. "), each _ <> ""),
                c = List.Count(p) = 1 and Text.Length(p{0}) = 8
            in
                if c then {Number.From(Text.Start(p{0}, 4)), Number.From(Text.Middle(p{0}, 4, 2)), Number.From(Text.End(p{0}, 2))}
                else List.Transform(List.FirstN(p, 3), Number.From),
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
        MonthLen = (y, m) => if m <= 6 then 31 else if m <= 11 then 30 else Duration.Days(Nowruz(y + 1) - Nowruz(y)) - 336,
        ToDate = (j) => Date.AddDays(Nowruz(j{0}), (j{1} - 1) * 31 - (if j{1} > 7 then j{1} - 7 else 0) + j{2} - 1),
        ToJ = (d) =>
            let
                y0 = Date.Year(d) - 621,
                jy = if d < Nowruz(y0) then y0 - 1 else y0,
                off = Duration.Days(d - Nowruz(jy))
            in
                if off < 186 then {jy, Number.IntegerDivide(off, 31) + 1, Number.Mod(off, 31) + 1}
                else {jy, Number.IntegerDivide(off - 186, 30) + 7, Number.Mod(off - 186, 30) + 1},
        s = ToParts(StartDate),
        a = ToDate(s),
        b0 = if EndDate = null or EndDate = "" then Date.From(DateTime.LocalNow()) else ToDate(ToParts(EndDate)),
        b = if IncludeEnd = true then Date.AddDays(b0, 1) else b0,
        e = ToJ(b),
        d0 = e{2} - s{2},
        borrow = d0 < 0,
        pm = if e{1} > 1 then e{1} - 1 else 12,
        py = if e{1} > 1 then e{0} else e{0} - 1,
        d = if borrow then d0 + MonthLen(py, pm) else d0,
        m0 = e{1} - s{1} - (if borrow then 1 else 0),
        m = if m0 < 0 then m0 + 12 else m0,
        y = e{0} - s{0} - (if m0 < 0 then 1 else 0)
    in
        [year = y, month = m, day = d, days = Duration.Days(b - a)],
    fnType = type function (
            StartDate as (type any meta [Documentation.FieldCaption = "تاریخ شروع", Documentation.SampleValues = {"1367/01/25"}]),
            optional EndDate as (type any meta [Documentation.FieldCaption = "تاریخ پایان (خالی = امروز)", Documentation.SampleValues = {"1400/10/17"}]),
            optional IncludeEnd as (type logical meta [Documentation.FieldCaption = "روز پایان هم حساب شود؟", Documentation.AllowedValues = {true, false}])
        ) as record
        meta [
            Documentation.Name = "J_Diff",
            Documentation.Description = "اختلاف دقیق دو تاریخ شمسی به سال، ماه، روز و تعداد کل روزها (مثلاً برای سابقهٔ کار و سنوات).",
            Documentation.Category = "Date",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {[Description = "با احتساب روز پایان", Code = "J_Diff(""1367/01/25"", ""1400/10/17"", true)", Result = "[year = 33, month = 8, day = 23, days = 12322]"]}]
in
    Value.ReplaceType(fn, fnType)
