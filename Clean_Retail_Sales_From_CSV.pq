let
    Source = Csv.Document(
        File.Contents("retail_store_sales.csv"),
        [Delimiter=",", Columns=11, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),

    ReplacedEmpty = Table.ReplaceValue(PromotedHeaders, "", null, Replacer.ReplaceValue, {
        "Item", "Price Per Unit", "Quantity", "Total Spent", "Discount Applied"
    }),

    TypedInitial = Table.TransformColumnTypes(ReplacedEmpty, {
        {"Transaction ID", type text},
        {"Customer ID", type text},
        {"Category", type text},
        {"Item", type text},
        {"Price Per Unit", type number},
        {"Quantity", Int64.Type},
        {"Total Spent", type number},
        {"Payment Method", type text},
        {"Location", type text},
        {"Transaction Date", type date},
        {"Discount Applied", type text}
    }, "en-US"),

    TrimmedText = Table.TransformColumns(TypedInitial, {
        {"Transaction ID", each if _ = null then null else Text.Trim(Text.Clean(_)), type text},
        {"Customer ID", each if _ = null then null else Text.Trim(Text.Clean(_)), type text},
        {"Category", each if _ = null then null else Text.Trim(Text.Clean(_)), type text},
        {"Item", each if _ = null then null else Text.Trim(Text.Clean(_)), type text},
        {"Payment Method", each if _ = null then null else Text.Trim(Text.Clean(_)), type text},
        {"Location", each if _ = null then null else Text.Trim(Text.Clean(_)), type text}
    }),

    Deduplicated = Table.Distinct(TrimmedText, {"Transaction ID"}),

    RecoveredPriceCol = Table.AddColumn(
        Deduplicated,
        "Price_Clean",
        each if [Price Per Unit] <> null then [Price Per Unit]
             else if [Total Spent] <> null and [Quantity] <> null and [Quantity] > 0
             then Number.Round([Total Spent] / [Quantity], 2)
             else null,
        type number
    ),
    ReplacedPrice = Table.RenameColumns(
        Table.RemoveColumns(RecoveredPriceCol, {"Price Per Unit"}),
        {{"Price_Clean", "Price Per Unit"}}
    ),

    ValidItemLookup = Table.Distinct(
        Table.SelectColumns(
            Table.SelectRows(ReplacedPrice, each [Item] <> null and [Price Per Unit] <> null),
            {"Category", "Price Per Unit", "Item"}
        ),
        {"Category", "Price Per Unit"}
    ),
    MergedLookup = Table.NestedJoin(
        ReplacedPrice,
        {"Category", "Price Per Unit"},
        ValidItemLookup,
        {"Category", "Price Per Unit"},
        "LookupMatch",
        JoinKind.LeftOuter
    ),
    ExpandedLookup = Table.ExpandTableColumn(MergedLookup, "LookupMatch", {"Item"}, {"Lookup_Item"}),
    RecoveredItemCol = Table.AddColumn(
        ExpandedLookup,
        "Item_Clean",
        each if [Item] <> null then [Item] else [Lookup_Item],
        type text
    ),
    CleanedItem = Table.RenameColumns(
        Table.RemoveColumns(RecoveredItemCol, {"Item", "Lookup_Item"}),
        {{"Item_Clean", "Item"}}
    ),

    FilteredComplete = Table.SelectRows(CleanedItem, each [Quantity] <> null and [Total Spent] <> null),

    StandardizedDiscount = Table.AddColumn(
        FilteredComplete,
        "Discount_Clean",
        each if [Discount Applied] = null or Text.Trim([Discount Applied]) = "" then "Unknown"
             else if Text.Lower(Text.Trim([Discount Applied])) = "true" then "Yes"
             else if Text.Lower(Text.Trim([Discount Applied])) = "false" then "No"
             else [Discount Applied],
        type text
    ),
    CleanedDiscount = Table.RenameColumns(
        Table.RemoveColumns(StandardizedDiscount, {"Discount Applied"}),
        {{"Discount_Clean", "Discount Applied"}}
    ),

    AddedYear = Table.AddColumn(CleanedDiscount, "Year", each Date.Year([Transaction Date]), Int64.Type),
    AddedQuarter = Table.AddColumn(AddedYear, "Quarter", each "Q" & Number.ToText(Date.QuarterOfYear([Transaction Date])), type text),
    AddedMonthNum = Table.AddColumn(AddedQuarter, "Month Number", each Date.Month([Transaction Date]), Int64.Type),
    AddedMonthName = Table.AddColumn(AddedMonthNum, "Month Name", each Date.ToText([Transaction Date], "MMM", "en-US"), type text),
    AddedYearMonth = Table.AddColumn(AddedMonthName, "Year-Month", each Date.ToText([Transaction Date], "yyyy-MM", "en-US"), type text),

    Reordered = Table.ReorderColumns(AddedYearMonth, {
        "Transaction ID", "Transaction Date", "Year", "Quarter", "Month Number", "Month Name", "Year-Month",
        "Customer ID", "Category", "Item", "Price Per Unit", "Quantity", "Total Spent",
        "Payment Method", "Location", "Discount Applied"
    })
in
    Reordered