// fn_AddTotalRow v2.0 — افزودن ردیف جمع به انتهای جدول
// تغییرات نسبت به v1: جمع دقیق هر ستون عددی با List.Sum (v1 از میانگین × تعداد استفاده می‌کرد که با سلول‌های خالی اشتباه می‌شد)،
// نادیده گرفتن متن‌ها و خالی‌ها، برچسب دلخواه برای ردیف جمع، و ستون‌های غیرعددی خالی می‌مانند
// نویسنده: محمود بنی‌اسدی (SoftwareTrain) — www.arshad-hesabdar.ir
let
    fn = (tbl as table, optional Label as nullable text) as table =>
    let
        cols = Table.ColumnNames(tbl),
        sums = List.Transform(List.Skip(cols), (c) =>
                    let v = List.Select(Table.Column(tbl, c), each _ is number)
                    in if List.IsEmpty(v) then null else List.Sum(v)),
        totalRow = Record.FromList({if Label = null then "جمع" else Label} & sums, cols)
    in
        tbl & Table.FromRecords({totalRow}),
    FunctionType = type function (
            tbl as (type table meta [Documentation.FieldCaption = "جدول"]),
            optional Label as (type text meta [Documentation.FieldCaption = "برچسب ردیف جمع", Documentation.SampleValues = {"جمع کل"}])
        ) as table
        meta [
            Documentation.Name = "fn_AddTotalRow",
            Documentation.Description = "افزودن ردیف جمع به جدول (جمع ستون‌های عددی؛ برچسب در ستون اول). Adds a total row.",
            Documentation.Category = "Table",
            Documentation.Version = "2.0",
            Documentation.Author = "Mahmoud Bani Asadi — www.arshad-hesabdar.ir",
            Documentation.Examples = {[Description = "", Code = "fn_AddTotalRow(#table({""کالا"", ""مبلغ""}, {{""الف"", 10}, {""ب"", null}, {""ج"", 5}}))",
                                       Result = "#table({""کالا"", ""مبلغ""}, {{""الف"", 10}, {""ب"", null}, {""ج"", 5}, {""جمع"", 15}})"]}]
in
    Value.ReplaceType(fn, FunctionType)
