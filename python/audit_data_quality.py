"""Audit the existing V2 expense dataset. No source CSV files are changed."""
import json
from collections import Counter
from pathlib import Path

import matplotlib
matplotlib.use("Agg")  # Save charts without opening a GUI.
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "final"
REPORTS = ROOT / "reports"
START = pd.Timestamp("2023-01-01")
END = pd.Timestamp("2025-12-31")
AS_OF = pd.Timestamp("2026-03-31")
ROWS, BATCH, EMPLOYEES = 500_000, 100_000, 30_000

# These lists match the saved V2 generator.
SCHEMA = {
    "departments": "department_id department_name business_unit",
    "employees": "employee_id employee_name department_id location grade manager_id hire_date country is_manager",
    "categories": "category_id category_name policy_limit",
    "vendors": "vendor_id vendor_name category_id city",
    "dates": "date year quarter month month_name day_name is_weekend is_holiday is_holiday_india is_holiday_singapore is_holiday_united_kingdom is_holiday_united_arab_emirates",
    "budgets": "department_id year month budget_amount",
    "claims": "claim_id employee_id category_id vendor_id expense_date submission_date amount payment_method receipt_no original_currency exchange_rate original_amount over_limit late_submission missing_required_receipt policy_violation status decision_date rejection_reason",
    "reimbursements": "reimbursement_id claim_id approval_date payment_date paid_amount reimbursement_status approved_amount",
    "anomaly_labels": "source_claim_id claim_id pattern",
}
KEYS = {
    "departments": ["department_id"], "employees": ["employee_id"],
    "categories": ["category_id"], "vendors": ["vendor_id"],
    "dates": ["date"], "budgets": ["department_id", "year", "month"],
}
MASTER_COUNTS = {
    "departments": 10, "employees": EMPLOYEES, "categories": 9,
    "vendors": 2000, "dates": 1186, "budgets": 360,
}

failures = Counter()
metrics = Counter()
patterns = Counter()
claim_status = Counter()
payment_status = Counter()


def check(name, bad):
    """Accumulate invalid rows, or 1 for a failed scalar condition."""
    if isinstance(bad, pd.Series):
        bad = bad.fillna(True).sum()
    elif isinstance(bad, np.ndarray):
        bad = np.count_nonzero(bad)
    failures[name] += int(bad)


def read(table, suffix=""):
    path = DATA / f"{table}{suffix}.csv"
    df = pd.read_csv(path)
    expected = SCHEMA[table].split()
    if list(df.columns) != expected:
        raise ValueError(f"Unexpected columns in {path.name}")
    return df


def numeric(series):
    return pd.to_numeric(series, errors="coerce")


def date(series):
    return pd.to_datetime(series, errors="coerce")


def primary_key(df, columns):
    return df[columns].isna().any(axis=1) | df.duplicated(columns, keep=False)


def foreign_key(values, keys, nullable=False):
    bad = ~values.isin(keys)
    return bad & values.notna() if nullable else bad


def invalid_positive(values):
    v = numeric(values)
    return v.isna() | ~np.isfinite(v) | (v <= 0)


def close(a, b):
    return np.isclose(a, b, rtol=0, atol=0.001, equal_nan=False)


def main():
    manifest = json.loads((DATA / "manifest.json").read_text(encoding="utf-8"))
    expected_config = {
        "generator_version": "2.0", "synthetic": True, "rows": ROWS,
        "employees": EMPLOYEES, "vendors": 2000, "batch_size": BATCH,
        "start": str(START.date()), "end": str(END.date()),
        "as_of": str(AS_OF.date()), "currency": "INR",
        "labels_included": True, "seed": 42, "validation": "passed",
    }
    check("Manifest configuration", any(manifest.get(k) != v for k, v in expected_config.items()))
    expected_files = {f"{t}.csv" for t in MASTER_COUNTS}
    expected_files |= {f"{t}_{i:03d}.csv" for t in
                       ("claims", "reimbursements", "anomaly_labels")
                       for i in range(1, 6)}
    actual_files = {p.name for p in DATA.glob("*.csv")}
    if expected_files - actual_files:
        raise FileNotFoundError(f"Missing CSV files: {sorted(expected_files - actual_files)}")
    check("CSV file inventory", len(actual_files ^ expected_files))

    masters = {t: read(t) for t in MASTER_COUNTS}
    for t, df in masters.items():
        check(f"{t}: row count", len(df) != MASTER_COUNTS[t])
        check(f"{t}: primary key", primary_key(df, KEYS[t]))
        required = [c for c in df.columns if not (t == "employees" and c == "manager_id")]
        check(f"{t}: required values", df[required].isna().any(axis=1))
        metrics[t] = len(df)

    dept, emp, cat = (masters[t] for t in ("departments", "employees", "categories"))
    ven, dates, budgets = (masters[t] for t in ("vendors", "dates", "budgets"))
    check("Employee department FK", foreign_key(emp.department_id, dept.department_id))
    check("Employee manager FK", foreign_key(emp.manager_id, emp.employee_id, nullable=True))
    check("Manager assignment", ~emp.is_manager.isin([0, 1]) |
          ((emp.is_manager == 1) & emp.manager_id.notna()) |
          ((emp.is_manager == 0) & (emp.manager_id.isna() | (emp.manager_id == emp.employee_id))))
    manager_ids = emp.loc[emp.is_manager == 1, "employee_id"]
    check("Reports assigned to actual managers",
          (emp.is_manager == 0) & ~emp.manager_id.isin(manager_ids))
    check("Employee hire dates", date(emp.hire_date).isna() | (date(emp.hire_date) > END))
    check("Vendor category FK", foreign_key(ven.category_id, cat.category_id))
    check("Category policy limits", invalid_positive(cat.policy_limit))
    check("Budget department FK", foreign_key(budgets.department_id, dept.department_id))
    check("Budget periods", ~budgets.year.isin([2023, 2024, 2025]) |
          ~budgets.month.isin(range(1, 13)))
    check("Budget amounts", invalid_positive(budgets.budget_amount))
    calendar = date(dates.date)
    check("Calendar coverage", set(calendar) != set(pd.date_range(START, AS_OF)))
    check("Calendar year/month/quarter", (calendar.dt.year != dates.year) |
          (calendar.dt.month != dates.month) | (calendar.dt.quarter != dates.quarter))
    check("Calendar weekend flag", dates.is_weekend != (calendar.dt.day_of_week >= 5).astype(int))

    # Small lookup tables remain in memory. drop_duplicates lets the audit
    # report bad master keys without creating ambiguous lookup indexes.
    hired = emp.drop_duplicates("employee_id").set_index("employee_id").hire_date
    limits = cat.drop_duplicates("category_id").set_index("category_id").policy_limit
    vendor_category = ven.drop_duplicates("vendor_id").set_index("vendor_id").category_id
    expected_fx = {"INR": 1, "SGD": 62, "GBP": 107, "AED": 23}

    for i in range(1, 6):
        suffix = f"_{i:03d}"
        c, r, a = (read(t, suffix) for t in ("claims", "reimbursements", "anomaly_labels"))
        print(f"Auditing batch {i}/5: {len(c):,} claims", flush=True)
        metrics.update({"claims": len(c), "reimbursements": len(r), "anomaly_labels": len(a)})
        first = (i - 1) * BATCH + 1
        check("Claim batch size", len(c) != BATCH)
        check("Claim ID sequence / global uniqueness",
              not np.array_equal(c.claim_id.to_numpy(), np.arange(first, first + BATCH)))
        check("Claim primary key", primary_key(c, ["claim_id"]))
        required = [col for col in c.columns if col not in
                    ("vendor_id", "receipt_no", "decision_date", "rejection_reason")]
        check("Claim required fields", c[required].isna().any(axis=1))
        check("Claim employee FK", foreign_key(c.employee_id, emp.employee_id))
        check("Claim category FK", foreign_key(c.category_id, cat.category_id))
        check("Claim vendor FK (nullable)", foreign_key(c.vendor_id, ven.vendor_id, nullable=True))
        check("Vendor category consistency", c.vendor_id.notna() &
              (c.vendor_id.map(vendor_category) != c.category_id))
        exp, sub, dec = (date(c[t]) for t in ("expense_date", "submission_date", "decision_date"))
        check("Expense and submission dates", exp.isna() | sub.isna() |
              ~exp.between(START, END) | (sub < exp) | (sub > AS_OF))
        hire = date(c.employee_id.map(hired))
        check("Expenses before employee hire", hire.isna() | (exp < hire))
        check("Claim positive amount", invalid_positive(c.amount))
        check("Original positive amount", invalid_positive(c.original_amount))
        check("Exchange rate positive", invalid_positive(c.exchange_rate))
        check("Fictional FX rate mapping", ~close(numeric(c.exchange_rate),
              c.original_currency.map(expected_fx)))
        converted = (numeric(c.original_amount) * numeric(c.exchange_rate)).round(2)
        check("INR currency conversion", ~close(numeric(c.amount), converted))

        over = numeric(c.amount) > c.category_id.map(limits)
        late = (sub - exp).dt.days > 60
        missing = c.receipt_no.isna() & (numeric(c.amount) > 1000)
        for name, calculated in (("over_limit", over), ("late_submission", late),
                                 ("missing_required_receipt", missing),
                                 ("policy_violation", over | late | missing)):
            check(f"Recalculate {name}", numeric(c[name]) != calculated.astype(int))

        pending, rejected, approved = (c.status == t for t in ("Pending", "Rejected", "Approved"))
        check("Claim status domain", ~(pending | rejected | approved))
        check("Decision date rules", (pending & c.decision_date.notna()) |
              (~pending & (dec.isna() | (dec < sub) | (dec > AS_OF))))
        check("Rejection reason rules", (rejected & c.rejection_reason.isna()) |
              (~rejected & c.rejection_reason.notna()))

        # Intentional missing values and duplicate-like records are observations.
        metrics["missing_vendor"] += int(c.vendor_id.isna().sum())
        metrics["missing_receipt"] += int(c.receipt_no.isna().sum())
        metrics["policy_violations"] += int((numeric(c.policy_violation) == 1).sum())
        duplicate_columns = ["employee_id", "category_id", "vendor_id",
                             "expense_date", "submission_date", "amount", "receipt_no"]
        metrics["within_batch_duplicate_candidates"] += int(
            c.duplicated(duplicate_columns, keep=False).sum())
        claim_status.update(c.status.value_counts().to_dict())

        check("Reimbursement primary key", primary_key(r, ["reimbursement_id"]))
        check("Reimbursement claim uniqueness", primary_key(r, ["claim_id"]))
        check("Reimbursement one-to-one ID", r.reimbursement_id != r.claim_id)
        check("Approved claim missing reimbursement", ~c.loc[approved, "claim_id"].isin(r.claim_id))
        check("Only approved claims reimbursed", foreign_key(r.claim_id, c.loc[approved, "claim_id"]))
        lookup = c.drop_duplicates("claim_id").set_index("claim_id")
        check("Reimbursement approval date", date(r.approval_date).isna() |
              (date(r.approval_date) != date(r.claim_id.map(lookup.decision_date))))
        approved_amount = numeric(r.approved_amount)
        claim_amount = numeric(r.claim_id.map(lookup.amount))
        policy_limit = r.claim_id.map(lookup.category_id).map(limits)
        check("Approved amount constraints", invalid_positive(approved_amount) |
              claim_amount.isna() | policy_limit.isna() |
              (approved_amount > claim_amount) | (approved_amount > policy_limit))
        paid, waiting = (r.reimbursement_status == t for t in ("Paid", "Awaiting Payment"))
        check("Reimbursement status domain", ~(paid | waiting))
        pdate, adate = date(r.payment_date), date(r.approval_date)
        check("Paid date and amount", paid & (pdate.isna() | (pdate < adate) |
              (pdate > AS_OF) | ~close(numeric(r.paid_amount), approved_amount)))
        check("Awaiting payment nulls", waiting & (r.payment_date.notna() | r.paid_amount.notna()))
        payment_status.update(r.reimbursement_status.value_counts().to_dict())

        check("Anomaly label count per batch", len(a) != BATCH * 5 // 1000)
        check("Anomaly label IDs unique", primary_key(a, ["claim_id"]) |
              primary_key(a, ["source_claim_id"]))
        check("Anomaly label source and target references",
              foreign_key(a.claim_id, c.claim_id) | foreign_key(a.source_claim_id, c.claim_id) |
              (a.claim_id == a.source_claim_id))
        check("Anomaly pattern domain", ~a.pattern.isin([
            "Exact duplicate", "Near duplicate", "Cross-employee duplicate", "Split expense"]))
        patterns.update(a.pattern.value_counts().to_dict())
        del c, r, a, lookup

    expected = manifest["counts"]
    actual = {
        "claims": metrics["claims"], "reimbursements": metrics["reimbursements"],
        "approved": claim_status["Approved"], "rejected": claim_status["Rejected"],
        "pending": claim_status["Pending"], "paid": payment_status["Paid"],
        "awaiting_payment": payment_status["Awaiting Payment"],
        "policy_violations": metrics["policy_violations"],
        "injected_patterns": metrics["anomaly_labels"],
    }
    for k, value in actual.items():
        check(f"Manifest reconciliation: {k}", value != expected.get(k))
    check("Total claim reconciliation", sum(claim_status.values()) != ROWS)
    check("Approved vs reimbursement count", claim_status["Approved"] != metrics["reimbursements"])
    check("Total anomaly label reconciliation", metrics["anomaly_labels"] != 2500)
    check("Paid + awaiting reconciliation",
          payment_status["Paid"] + payment_status["Awaiting Payment"] != metrics["reimbursements"])

    REPORTS.mkdir(parents=True, exist_ok=True)
    report = pd.DataFrame([
        {"check": name, "violations": count, "status": "PASS" if count == 0 else "FAIL"}
        for name, count in failures.items()
    ])
    failed = int((report.status == "FAIL").sum())
    summary = {
        "result": "PASS" if failed == 0 else "FAIL",
        "checks": len(report), "passed": len(report) - failed, "failed": failed,
        "metrics": dict(metrics), "claim_status": dict(claim_status),
        "reimbursement_status": dict(payment_status), "anomaly_patterns": dict(patterns),
    }
    report.to_csv(REPORTS / "data_quality_checks.csv", index=False)
    (REPORTS / "data_quality_summary.json").write_text(
        json.dumps(summary, indent=2) + "\n", encoding="utf-8")

    # Separate statuses and observations; anomaly counts are not failed checks.
    fig, axes = plt.subplots(1, 2, figsize=(11, 4.8), layout="constrained")
    bars = axes[0].bar(["Passed", "Failed"], [len(report)-failed, failed],
                      color=["#23866A", "#C34A4A"])
    axes[0].bar_label(bars, padding=3)
    axes[0].set_ylim(0, max(len(report)*1.15, 1))
    axes[0].set_title("Integrity checks")
    axes[0].set_ylabel("Number of checks")
    labels = ["Missing vendor", "Missing receipt", "Policy violations", "Injected labels"]
    vals = [metrics[k] for k in ("missing_vendor", "missing_receipt",
                                "policy_violations", "anomaly_labels")]
    bars = axes[1].barh(labels, vals, color="#477DAE")
    axes[1].bar_label(bars, fmt="%d", padding=3)
    axes[1].set_xlim(0, max(max(vals)*1.25, 1))
    axes[1].invert_yaxis()
    axes[1].set_title("Business observations (not integrity failures)")
    axes[1].set_xlabel("Claim rows / labels")
    fig.suptitle("Expense dataset — Data quality audit", fontweight="bold")
    fig.savefig(REPORTS / "data_quality_overview.png", dpi=150)
    plt.close(fig)

    print("\n" + report.to_string(index=False))
    print(f"\nChecks: {len(report)} | Passed: {len(report)-failed} | Failed: {failed}")
    print(json.dumps(summary, indent=2))
    print(f"Reports saved to: {REPORTS}")
    if failed:
        raise SystemExit("DATA QUALITY AUDIT: FAILED")
    print("DATA QUALITY AUDIT: PASSED")


if __name__ == "__main__":
    main()
