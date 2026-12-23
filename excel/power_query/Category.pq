let
    Source = Sql.Database("DESKTOP-FIRASCA\SQLEXPRESS", "ExpenseAnalyticsDB",
        [Query = "SELECT * FROM gold.vw_excel_category ORDER BY claimed_inr DESC, category_name OPTION(MAXDOP 1);"]),
    Typed = Table.TransformColumnTypes(Source, {{"claims", Int64.Type}, {"claimed_inr", Currency.Type}, {"approved_inr", Currency.Type}, {"policy_violations", Int64.Type}})
in
    Typed
