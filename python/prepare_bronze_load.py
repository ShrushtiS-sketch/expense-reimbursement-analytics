"""Validate V2 CSVs and generate the SQL Server Bronze load invocation.
Standard library only. Reads sources; never modifies or regenerates them.
"""
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "final"
REPORTS = ROOT / "reports"
SQL = ROOT / "sql" / "bronze"
SCHEMA = {
    "departments": "department_id department_name business_unit",
    "categories": "category_id category_name policy_limit",
    "employees": "employee_id employee_name department_id location grade manager_id hire_date country is_manager",
    "vendors": "vendor_id vendor_name category_id city",
    "dates": "date year quarter month month_name day_name is_weekend is_holiday is_holiday_india is_holiday_singapore is_holiday_united_kingdom is_holiday_united_arab_emirates",
    "budgets": "department_id year month budget_amount",
    "claims": "claim_id employee_id category_id vendor_id expense_date submission_date amount payment_method receipt_no original_currency exchange_rate original_amount over_limit late_submission missing_required_receipt policy_violation status decision_date rejection_reason",
    "reimbursements": "reimbursement_id claim_id approval_date payment_date paid_amount reimbursement_status approved_amount",
    "anomaly_labels": "source_claim_id claim_id pattern",
}
EXPECTED = {
    "departments": 10, "categories": 9, "employees": 30000, "vendors": 2000,
    "dates": 1186, "budgets": 360, "claims": 500000,
    "reimbursements": 467093, "anomaly_labels": 2500,
}
BATCHED = {"claims", "reimbursements", "anomaly_labels"}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sql_literal(value):
    return "N'" + str(value).replace("'", "''") + "'"


def inspect_file(path, table, order):
    expected_header = SCHEMA[table].split()
    endings = set()
    digest = hashlib.sha256()
    max_width = 0
    # Binary iteration captures exact source bytes, UTF-8 validity, row
    # terminators and the SHA-256 fingerprint without loading the entire file.
    def lines(file):
        for line in file:
            digest.update(line)
            if line.endswith(b"\r\n"):
                endings.add("0x0d0a")
            elif line.endswith(b"\n"):
                endings.add("0x0a")
            else:
                raise ValueError(f"{path.name}: row missing supported line ending")
            yield line.decode("utf-8")

    with path.open("rb") as file:
        reader = csv.reader(lines(file), strict=True)
        header = next(reader, None)
        require(header == expected_header, f"{path.name}: wrong header or order")
        rows = 0
        for row in reader:
            require(len(row) == len(expected_header),
                    f"{path.name}: wrong field count near line {reader.line_num}")
            for value in row:
                require("\r" not in value and "\n" not in value and "\x00" not in value,
                        f"{path.name}: embedded newline or NUL near line {reader.line_num}")
                width = len(value) if value.isascii() else len(value.encode("utf-16-le")) // 2
                require(width <= 100,
                        f"{path.name}: field exceeds NVARCHAR(100) near line {reader.line_num}")
                max_width = max(max_width, width)
            rows += 1
    require(len(endings) == 1, f"{path.name}: mixed row endings")
    require(rows > 0, f"{path.name}: empty file")
    return {
        "load_order": order, "target_table": table, "file_name": path.name,
        "expected_rows": rows, "size_bytes": path.stat().st_size,
        "row_terminator": next(iter(endings)), "headers": header,
        "max_field_width": max_width, "sha256": digest.hexdigest(),
    }


def main():
    manifest = json.loads((DATA / "manifest.json").read_text(encoding="utf-8"))
    quality = json.loads((REPORTS / "data_quality_summary.json").read_text(encoding="utf-8"))
    require(quality["result"] == "PASS" and quality["checks"] == 82 and quality["failed"] == 0,
            "Run the successful advanced data-quality audit first.")
    require(manifest["generator_version"] == "2.0" and manifest["validation"] == "passed"
            and manifest["rows"] == 500000 and manifest["batch_size"] == 100000
            and manifest["employees"] == 30000 and manifest["vendors"] == 2000
            and manifest["seed"] == 42 and manifest["labels_included"],
            "Unexpected V2 manifest configuration")
    require(manifest["counts"]["reimbursements"] == EXPECTED["reimbursements"]
            and manifest["counts"]["injected_patterns"] == EXPECTED["anomaly_labels"],
            "Manifest totals mismatch.")
    require(all(quality["metrics"][t] == n for t, n in EXPECTED.items()),
            "Quality report totals mismatch.")
    pairs = [(table, f"{table}_{i:03d}.csv") if table in BATCHED else (table, f"{table}.csv")
             for table in SCHEMA for i in (range(1, 6) if table in BATCHED else [1])]
    require({p.name for p in DATA.glob("*.csv")} == {name for _, name in pairs},
            "Expected exactly the 21 known CSV files; unexpected or missing file.")
    inventory, totals = [], Counter()
    for order, (table, name) in enumerate(pairs, 1):
        entry = inspect_file(DATA / name, table, order)
        if table == "claims":
            require(entry["expected_rows"] == 100000, f"{name}: wrong batch count")
        elif table == "anomaly_labels":
            require(entry["expected_rows"] == 500, f"{name}: wrong batch count")
        elif table == "reimbursements":
            require(entry["expected_rows"] <= 100000, f"{name}: wrong batch count")
        inventory.append(entry)
        totals[table] += entry["expected_rows"]
        print(f'{order:02d}/21 {name:<30} {entry["expected_rows"]:>9,}  {entry["row_terminator"]}  PASS')
    require(dict(totals) == EXPECTED, f"Table totals mismatch: {totals}")
    require(sum(totals.values()) == 1003158, "Grand total mismatch")
    REPORTS.mkdir(exist_ok=True)
    SQL.mkdir(parents=True, exist_ok=True)
    # JSON is the portable source inventory; SQL invocation uses this machine's path.
    (REPORTS / "bronze_source_inventory.json").write_text(
        json.dumps(inventory, indent=2) + "\n", encoding="utf-8")
    with (REPORTS / "bronze_source_inventory.csv").open("w", encoding="utf-8", newline="") as file:
        fields = [k for k in inventory[0] if k != "headers"]
        writer = csv.DictWriter(file, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(inventory)
    files_json = json.dumps(inventory, separators=(",", ":"), ensure_ascii=True)
    script = (
        "-- Generated by prepare_bronze_load.py. Regenerate after moving the project.\n"
        "USE ExpenseAnalyticsDB;\nGO\n"
        "IF DB_NAME() <> N'ExpenseAnalyticsDB'\n"
        "    THROW 51000, 'Wrong database.', 1;\n"
        f"DECLARE @FilesJson NVARCHAR(MAX) = {sql_literal(files_json)};\n"
        "EXEC bronze.usp_load_bronze\n"
        f"    @SourceRoot = {sql_literal(DATA.resolve())},\n"
        "    @FilesJson = @FilesJson;\n"
    )
    (SQL / "run_bronze_load.sql").write_text(script, encoding="utf-8-sig")
    print("\nSOURCE PREFLIGHT: PASSED")
    print(f"Files: {len(inventory)} | Tables: {len(totals)} | Records: {sum(totals.values()):,}")
    print(f"Maximum source field width: {max(x['max_field_width'] for x in inventory)} UTF-16 units")
    print(f"Generated: {SQL / 'run_bronze_load.sql'}")


if __name__ == "__main__":
    main()
