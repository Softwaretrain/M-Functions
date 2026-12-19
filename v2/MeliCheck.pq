// MeliCheck v2.0 — کنترل صحت کد ملی (۱۰ رقمی) و شناسهٔ ملی اشخاص حقوقی (۱۱ رقمی)
// تغییرات نسبت به v1: نوع خروجی درست (text)، پذیرش عدد یا متن، تبدیل ارقام فارسی/عربی، حذف فاصله و خط تیره،
// برگرداندن صفرهای ابتدای کد ملی که اکسل حذف کرده (۸ و ۹ رقمی)، رد کدهای تکراری مثل 1111111111، خروجی فارسی اختیاری
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (MeliNumber as any, optional Persian as nullable logical) as text =>
    let
        raw = if MeliNumber = null then "" else Text.From(MeliNumber, "en-US"),
        latin = List.Accumulate(
                    List.Zip({List.Transform({1776..1785} & {1632..1641}, Character.FromNumber),
                              List.Transform({48..57} & {48..57}, Character.FromNumber)}),
                    raw, (s, p) => Text.Replace(s, p{0}, p{1})),
        clean = Text.Remove(latin, {" ", "-", "_", ".", "/", Character.FromNumber(160), Character.FromNumber(8204)}),
        digitsOnly = clean <> "" and Text.Select(clean, {"0".."9"}) = clean,
        len0 = Text.Length(clean),
        code = if digitsOnly and len0 >= 8 and len0 <= 9 then Text.PadStart(clean, 10, "0") else clean,
        len = Text.Length(code),
        d = if digitsOnly then List.Transform(Text.ToList(code), Number.FromText) else {},
        // کد ملی: مجموع رقم‌ها × (۱۰ تا ۲)، باقی‌ماندهٔ تقسیم بر ۱۱
        r10 = if len = 10 then Number.Mod(List.Sum(List.Transform({0..8}, each (10 - _) * d{_})), 11) else null,
        ok10 = len = 10 and List.Count(List.Distinct(d)) > 1 and
               ((r10 < 2 and d{9} = r10) or (r10 >= 2 and d{9} = 11 - r10)),
        // شناسهٔ ملی: فرمول نسخهٔ ۱ (آزمایش‌شده روی شناسه‌های واقعی)
        w = {29, 27, 23, 19, 17, 29, 27, 23, 19, 247},
        r11 = if len = 11 then Number.Mod(List.Sum(List.Transform({0..9}, each w{_} * d{_})) + 460, 11) else null,
        ok11 = len = 11 and (if r11 = 10 then 0 else r11) = d{10},
        fa = Persian = true,
        result =
            if not digitsOnly then (if clean = "" then "" else if fa then "نامعتبر (غیرعددی)" else "Not a number")
            else if len = 10 then (if ok10 then (if fa then "کد ملی صحیح" else "Correct Meli") else (if fa then "کد ملی نادرست" else "Wrong Meli"))
            else if len = 11 then (if ok11 then (if fa then "شناسهٔ ملی صحیح" else "Correct National ID") else (if fa then "شناسهٔ ملی نادرست" else "Wrong National ID"))
            else if fa then "تعداد رقم نادرست" else "Wrong length"
    in
        result,
    fnType = type function (
            MeliNumber as (type any meta [Documentation.FieldCaption = "کد ملی / شناسهٔ ملی", Documentation.SampleValues = {"0012345679"}]),
            optional Persian as (type logical meta [Documentation.FieldCaption = "خروجی فارسی؟", Documentation.AllowedValues = {true, false}])
        ) as text
        meta [
            Documentation.Name = "MeliCheck",
            Documentation.Description = "کنترل صحت کد ملی یا شناسهٔ ملی. Validates Iranian national code (10 digits) or legal national ID (11 digits).",
            Documentation.Category = "Text",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {[Description = "صفر ابتدای کد حذف شده", Code = "MeliCheck(12345679, true)", Result = """کد ملی صحیح"""]}]
in
    Value.ReplaceType(fn, fnType)
