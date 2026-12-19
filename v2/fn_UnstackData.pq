// fn_UnstackData v2.0 — تبدیل یک ستون پشته‌شده (هر N ردیف یک رکورد) به جدول
// تغییرات نسبت به v1: مقادیر عددی و خالی بدون خطا، حذف فاصلهٔ اضافی، آخرین گروه ناقص با null کامل می‌شود،
// پارامتر حذف کاراکترها اختیاری شد
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
(StackedCol as list, StackedCount as number, NewNames as list, optional ExtraChars as list) as table =>
let
    chars = if ExtraChars = null then {} else ExtraChars,
    clean = List.Transform(StackedCol, each if _ = null then null else Text.Trim(Text.Remove(Text.From(_), chars))),
    rows = List.Transform(List.Split(clean, StackedCount), each _ & List.Repeat({null}, StackedCount - List.Count(_)))
in
    #table(NewNames, rows)
