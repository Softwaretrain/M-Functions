// fn_PersianToEnglishNumber v2.0 — تبدیل ارقام فارسی و عربی به انگلیسی
// تغییرات نسبت به v1: تبدیل ممیز فارسی «٫» به نقطه و جداکنندهٔ «٬» به ویرگول؛ گزینهٔ اختیاری خروجی عددی
// (با حذف جداکنندهٔ هزارگان)؛ مقدار null بدون خطا برمی‌گردد
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (input as any, optional ToNumber as nullable logical) as any =>
    let
        txt = if input = null then null else Text.From(input),
        map = List.Buffer(List.Zip({
                List.Transform({1776..1785} & {1632..1641} & {1643, 1644}, Character.FromNumber),
                List.Transform({48..57} & {48..57} & {46, 44}, Character.FromNumber)})),
        out = if txt = null then null else List.Accumulate(map, txt, (x, y) => Text.Replace(x, y{0}, y{1})),
        result = if out = null then null
                 else if ToNumber = true then try Number.From(Text.Remove(out, {",", " "}), "en-US") otherwise null
                 else out
    in
        result,
    FunctionType = type function (
            input as (type text meta [Documentation.FieldCaption = "متن یا عدد فارسی", Documentation.SampleValues = {"۱۲۳فاکتور"}]),
            optional ToNumber as (type logical meta [Documentation.FieldCaption = "خروجی عددی؟", Documentation.AllowedValues = {true, false}])
        ) as any
        meta [
            Documentation.Name = "fn_PersianToEnglishNumber",
            Documentation.Description = "تبدیل ارقام فارسی و عربی به انگلیسی، با گزینهٔ تبدیل به عدد. Converts Persian/Arabic digits to Latin digits.",
            Documentation.Category = "Text",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {
                [Description = "متن", Code = "fn_PersianToEnglishNumber(""۱۲۳فاکتور"")", Result = """123فاکتور"""],
                [Description = "عدد با ممیز فارسی", Code = "fn_PersianToEnglishNumber(""۱٬۲۵۰٫۵"", true)", Result = "1250.5"]}]
in
    Value.ReplaceType(fn, FunctionType)
