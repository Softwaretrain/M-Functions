// fxAIChat v2.0 (جایگزین fxOpenAI) — پرسیدن از مدل‌های زبانی سازگار با OpenAI در Power Query
// تغییرات نسبت به fxOpenAI: مدل و نقطهٔ پایانی قدیمی text-davinci-003 و /v1/completions دیگر کار نمی‌کنند؛ این نسخه از
// /chat/completions استفاده می‌کند. JSON با Json.FromValue ساخته می‌شود (v1 با " یا شکست خط در پرسش خراب می‌شد).
// کلید API داخل کد نوشته نمی‌شود و به‌صورت پارامتر می‌آید. با BaseUrl می‌توان سرویس‌های سازگار دیگر (مثل DeepSeek) را هم صدا زد.
// هشدار: به ارقام و واقعیت‌هایی که مدل می‌دهد بدون بررسی اعتماد نکنید. ایدهٔ اولیه: @avatrol
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (prompt as text, model as text, apiKey as text, optional BaseUrl as nullable text,
          optional maxTokens as nullable number, optional temperature as nullable number, optional system as nullable text) as text =>
    let
        base = if BaseUrl = null then "https://api.openai.com/v1" else BaseUrl,
        body = [
            model = model,
            messages = (if system = null then {} else {[role = "system", content = system]}) & {[role = "user", content = prompt]},
            max_tokens = if maxTokens = null then 500 else maxTokens,
            temperature = if temperature = null then 0.3 else temperature],
        resp = Web.Contents(base, [
                RelativePath = "chat/completions",
                Headers = [#"Content-Type" = "application/json", Authorization = "Bearer " & apiKey],
                Content = Json.FromValue(body),
                ManualStatusHandling = {400, 401, 402, 403, 404, 429, 500, 503}]),
        status = Value.Metadata(resp)[Response.Status],
        json = Json.Document(resp),
        result = if status = 200 then json[choices]{0}[message][content]
                 else error Error.Record("AI request failed", "HTTP " & Text.From(status) & ": " & (try json[error][message] otherwise "خطای ناشناخته"))
    in
        result,
    fnType = type function (
            prompt as (type text meta [Documentation.FieldCaption = "پرسش"]),
            model as (type text meta [Documentation.FieldCaption = "نام مدل", Documentation.SampleValues = {"deepseek-chat"}]),
            apiKey as (type text meta [Documentation.FieldCaption = "کلید API (از یک پارامتر بخوانید، نه متن ثابت)"]),
            optional BaseUrl as (type text meta [Documentation.FieldCaption = "آدرس پایه", Documentation.SampleValues = {"https://api.deepseek.com"}]),
            optional maxTokens as (type number meta [Documentation.FieldCaption = "حداکثر توکن"]),
            optional temperature as (type number meta [Documentation.FieldCaption = "دما (۰ تا ۲)"]),
            optional system as (type text meta [Documentation.FieldCaption = "دستور سیستمی"])
        ) as text
        meta [
            Documentation.Name = "fxAIChat",
            Documentation.Description = "پرسیدن از مدل زبانی سازگار با OpenAI Chat Completions. Calls an OpenAI-compatible chat model.",
            Documentation.Category = "AI",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir"]
in
    Value.ReplaceType(fn, fnType)
