// fn_ABH v2.0 — تبدیل عدد به حروف فارسی (مثلاً برای مبلغ چک و فاکتور)
// تغییرات نسبت به v1: نوع ورودی درست (عدد)، پذیرش متن عددی با ارقام فارسی و جداکنندهٔ هزارگان،
// رفع خطای اعشارهای خیلی کوچک (مثل 0.000001 که به‌صورت 1E-06 نوشته می‌شد)، پیام روشن برای اعداد بیش از ۱۵ رقم،
// پسوند واحد اختیاری (مثلاً «ریال»)
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn_ABH = (n as any, optional Unit as nullable text) as text =>
    let
        latin = if n is text then
                    Text.Remove(List.Accumulate(
                        List.Zip({List.Transform({1776..1785} & {1632..1641} & {1643}, Character.FromNumber),
                                  List.Transform({48..57} & {48..57} & {46}, Character.FromNumber)}),
                        n, (s, p) => Text.Replace(s, p{0}, p{1})), {",", Character.FromNumber(1644), " "})
                else n,
        num = if n = null or latin = "" then null else Number.From(latin, "en-US"),
        sign = if num <> null and num < 0 then "منفی " else "",
        a = if num = null then 0 else Number.Abs(num),
        int0 = Number.RoundDown(a),
        dec0 = Number.Round((a - int0) * 1000000),   // شش رقم اعشار به‌صورت عدد صحیح
        intPart = if dec0 = 1000000 then int0 + 1 else int0,
        dec6 = if dec0 = 1000000 then 0 else dec0,
        Hundreds = {"", "صد", "دویست", "سیصد", "چهارصد", "پانصد", "ششصد", "هفتصد", "هشتصد", "نهصد"},
        Tens = {"", "", "بیست", "سی", "چهل", "پنجاه", "شصت", "هفتاد", "هشتاد", "نود"},
        Teens = {"ده", "یازده", "دوازده", "سیزده", "چهارده", "پانزده", "شانزده", "هفده", "هجده", "نوزده"},
        Ones = {"", "یک", "دو", "سه", "چهار", "پنج", "شش", "هفت", "هشت", "نه"},
        Three = (x as number) as text =>
            let
                h = Number.IntegerDivide(x, 100), t = Number.IntegerDivide(Number.Mod(x, 100), 10), o = Number.Mod(x, 10),
                parts = List.Select({Hundreds{h}, if t = 1 then Teens{o} else Tens{t}, if t = 1 then "" else Ones{o}}, each _ <> "")
            in
                Text.Combine(parts, " و "),
        Units = {"", " هزار", " میلیون", " میلیارد", " تریلیارد"},
        Words = (x as number) as text =>
            if x = 0 then "صفر"
            else Text.Combine(List.Reverse(List.RemoveNulls(List.Transform({0..4},
                    (i) => let g = Number.Mod(Number.IntegerDivide(x, Number.Power(1000, i)), 1000)
                           in if g = 0 then null else Three(g) & Units{i}))), " و "),
        decDigits = if dec6 = 0 then 0 else 6 - List.Count(List.Select({1..6}, (k) => Number.Mod(dec6, Number.Power(10, k)) = 0)),
        decValue = if dec6 = 0 then 0 else dec6 / Number.Power(10, 6 - decDigits),
        decUnit = {"دهم", "صدم", "هزارم", "ده‌هزارم", "صدهزارم", "میلیونیم"},
        decText = if dec6 = 0 then "" else Words(decValue) & " " & decUnit{decDigits - 1},
        body = if decText = "" then Words(intPart)
               else if intPart = 0 then decText
               else Words(intPart) & " ممیز " & decText,
        result = if num = null then ""
                 else if intPart >= 1000000000000000 then error "fn_ABH: عدد بیش از ۱۵ رقم پشتیبانی نمی‌شود"
                 else sign & body & (if Unit = null or Unit = "" then "" else " " & Unit)
    in
        result,
    FunctionType = type function (
            n as (type number meta [Documentation.FieldCaption = "عدد", Documentation.SampleValues = {1234567890.005}]),
            optional Unit as (type text meta [Documentation.FieldCaption = "واحد (اختیاری)", Documentation.SampleValues = {"ریال"}])
        ) as text
        meta [
            Documentation.Name = "fn_ABH",
            Documentation.Description = "تبدیل عدد به حروف فارسی (تا ۱۵ رقم صحیح و ۶ رقم اعشار). Converts a number to Persian words.",
            Documentation.Category = "Text",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {
                [Description = "عدد منفی", Code = "fn_ABH(-548654)", Result = """منفی پانصد و چهل و هشت هزار و ششصد و پنجاه و چهار"""],
                [Description = "مبلغ با واحد", Code = "fn_ABH(""۱۲,۵۰۰,۰۰۰"", ""ریال"")", Result = """دوازده میلیون و پانصد هزار ریال"""],
                [Description = "اعشار", Code = "fn_ABH(1234567890.005)", Result = """یک میلیارد و دویست و سی و چهار میلیون و پانصد و شصت و هفت هزار و هشتصد و نود ممیز پنج هزارم"""]}]
in
    Value.ReplaceType(fn_ABH, FunctionType)
