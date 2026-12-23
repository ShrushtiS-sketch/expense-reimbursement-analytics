let
    Source = Sql.Database("DESKTOP-FIRASCA\SQLEXPRESS", "ExpenseAnalyticsDB",
        [Query = "SELECT * FROM gold.vw_excel_department_month ORDER BY expense_month, department_name OPTION(MAXDOP 1);"]),
    Typed = Table.TransformColumnTypes(Source, {{"expense_month", type date}, {"expense_year", Int64.Type}, {"month_number", Int64.Type}, {"claims", Int64.Type}, {"approved_claims", Int64.Type}, {"paid_claims", Int64.Type}, {"unpaid_claims", Int64.Type}, {"policy_violations", Int64.Type}, {"paid_within_30", Int64.Type}, {"total_paid_turnaround_days", Int64.Type}, {"claimed_inr", Currency.Type}, {"approved_inr", Currency.Type}, {"paid_inr", Currency.Type}, {"outstanding_inr", Currency.Type}, {"budget_inr", Currency.Type}, {"variance_inr", Currency.Type}})
in
    Typed
