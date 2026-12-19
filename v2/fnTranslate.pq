// fnTranslate v2.0 — ترجمهٔ متن در Power Query
// تغییرات نسبت به v1: متن با Query رمزگذاری می‌شود (v1 با علامت‌هایی مثل & یا # خراب می‌شد)، همهٔ جمله‌ها کنار هم
// برمی‌گردند (نه با شکست خط)، زبان مبدأ پیش‌فرض auto و مقصد پیش‌فرض fa، نوع خروجی درست (text)
// توجه: این آدرس سرویس رسمی و مستند گوگل نیست و ممکن است تغییر کند یا محدود شود؛ برای کار حیاتی از API رسمی استفاده کنید.
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (txt as text, optional from as nullable text, optional to as nullable text) as text =>
    let
        src = Json.Document(Web.Contents("https://translate.googleapis.com", [
                RelativePath = "translate_a/single",
                Query = [client = "gtx", dt = "t", sl = if from = null then "auto" else from, tl = if to = null then "fa" else to, q = txt]])),
        out = Text.Combine(List.Transform(src{0}, each Text.From(_{0})), "")
    in
        out,
    fnType = type function (
            txt as (type text meta [Documentation.FieldCaption = "متن", Documentation.SampleValues = {"Hello, how are you?"}]),
            optional from as (type text meta [Documentation.FieldCaption = "زبان مبدأ (پیش‌فرض auto)", Documentation.SampleValues = {"en"}]),
            optional to as (type text meta [Documentation.FieldCaption = "زبان مقصد (پیش‌فرض fa)", Documentation.SampleValues = {"fa"}])
        ) as text
        meta [
            Documentation.Name = "fnTranslate",
            Documentation.Description = "ترجمهٔ متن. Translates text (unofficial Google endpoint).",
            Documentation.Category = "Text",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {[Description = "", Code = "fnTranslate(""Hello, how are you?"")", Result = """سلام، حال شما چطور است؟"""]}]
in
    Value.ReplaceType(fn, fnType)
