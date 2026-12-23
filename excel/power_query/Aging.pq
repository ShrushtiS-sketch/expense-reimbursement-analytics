let
    Source = Sql.Database("DESKTOP-FIRASCA\SQLEXPRESS", "ExpenseAnalyticsDB",
        [Query = "SELECT * FROM gold.vw_excel_aging ORDER BY bucket_order OPTION(MAXDOP 1);"]),
    Typed = Table.TransformColumnTypes(Source, {{"bucket_order", Int64.Type}, {"unpaid_claims", Int64.Type}, {"outstanding_inr", Currency.Type}})
in
    Typed
