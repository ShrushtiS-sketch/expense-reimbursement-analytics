"""Expense Analytics V2: read-only, batch-wise exploratory data analysis.

Run from any directory after saving in the project's python folder.
Results are written to reports/eda. No raw CSV files are changed.
"""
from pathlib import Path
import json
import time

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import seaborn as sns

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "final"
OUT = ROOT / "reports" / "eda"
AS_OF = pd.Timestamp("2026-03-31")
CRORE = 10_000_000

GROUPS = {
    "monthly": ["month"],
    "annual": ["year"],
    "department": ["department"],
    "category": ["category"],
    "location": ["location"],
    "vendor": ["vendor"],
    "department_month": ["department_id", "month"],
}
SUM_COLUMNS = [
    "claims", "claimed_paise", "approved_count", "rejected_count",
    "pending_count", "violation_count", "approved_paise", "paid_paise",
    "outstanding_paise", "paid_count", "awaiting_count",
    "approval_days_sum", "paid_days_sum",
]
MONEY = {
    "claimed_paise": "claimed_inr",
    "approved_paise": "approved_inr",
    "paid_paise": "paid_inr",
    "outstanding_paise": "outstanding_inr",
}


def require(condition, message):
    if not bool(condition):
        raise ValueError(message)


def paise(values):
    # All source INR amounts have two decimals. Aggregate integer paise.
    return np.rint(values.to_numpy(dtype="float64") * 100).astype("int64")


def ratio(numerator, denominator):
    return numerator.div(denominator.where(denominator != 0))


def aggregate(frame, keys):
    return frame.groupby(keys, dropna=False, sort=False)[SUM_COLUMNS].sum()


def combine(parts):
    combined = pd.concat(parts)
    return combined.groupby(level=list(range(combined.index.nlevels))).sum()


def enrich(frame):
    """Calculate weighted metrics AFTER combining batch totals."""
    result = frame.copy()
    for source, target in MONEY.items():
        result[target] = result.pop(source) / 100
    result["approval_rate_pct"] = 100 * ratio(result.approved_count, result.claims)
    result["violation_rate_pct"] = 100 * ratio(result.violation_count, result.claims)
    result["avg_claim_inr"] = ratio(result.claimed_inr, result.claims)
    result["avg_approval_days"] = ratio(result.approval_days_sum, result.approved_count)
    result["avg_paid_turnaround_days"] = ratio(result.paid_days_sum, result.paid_count)
    return result.drop(columns=["approval_days_sum", "paid_days_sum"])


def export(frame, name):
    frame.to_csv(OUT / f"{name}.csv", index=False, float_format="%.4f")


def save_figure(fig, name):
    fig.savefig(OUT / f"{name}.png", dpi=160, bbox_inches="tight")
    plt.close(fig)


def main():
    start = time.perf_counter()
    manifest = json.loads((DATA / "manifest.json").read_text(encoding="utf-8"))
    quality = json.loads((ROOT / "reports" / "data_quality_summary.json").read_text(encoding="utf-8"))
    require(quality["result"] == "PASS" and quality["failed"] == 0,
            "Run the data quality audit successfully before EDA.")
    require(manifest["generator_version"] == "2.0" and manifest["validation"] == "passed",
            "Expected a validated V2 manifest.")
    require(manifest["rows"] == 500_000 and manifest["batch_size"] == 100_000
            and manifest["employees"] == 30_000 and manifest["seed"] == 42,
            "Unexpected dataset configuration.")
    require(manifest["start"] == "2023-01-01" and manifest["end"] == "2025-12-31"
            and manifest["as_of"] == str(AS_OF.date()), "Unexpected analysis period.")

    emp = pd.read_csv(DATA / "employees.csv", usecols=["employee_id", "department_id", "location"]).set_index("employee_id")
    dept = pd.read_csv(DATA / "departments.csv").set_index("department_id")
    cats = pd.read_csv(DATA / "categories.csv").set_index("category_id")
    vendors = pd.read_csv(DATA / "vendors.csv", usecols=["vendor_id", "vendor_name"]).set_index("vendor_id")
    budgets = pd.read_csv(DATA / "budgets.csv")
    require(len(budgets) == 360 and not budgets.duplicated(["department_id", "year", "month"]).any(),
            "Unexpected budget key or count.")
    budgets["month"] = pd.to_datetime(dict(year=budgets.year, month=budgets.month, day=1)).dt.strftime("%Y-%m")
    budgets["budget_paise"] = paise(budgets.budget_amount)
    require((budgets.budget_paise > 0).all(), "Invalid budget amounts.")

    parts = {name: [] for name in GROUPS}
    amount_arrays, lag_arrays, flag_arrays, paid_day_arrays = [], [], [], []
    # Only selected columns are loaded; small dimension tables remain in memory.
    claim_cols = ["claim_id", "employee_id", "category_id", "vendor_id", "expense_date",
                  "submission_date", "amount", "status", "decision_date", "policy_violation"]
    reimb_cols = ["claim_id", "approval_date", "payment_date", "approved_amount",
                  "paid_amount", "reimbursement_status"]
    for i in range(1, 6):
        suffix = f"{i:03d}"
        c = pd.read_csv(DATA / f"claims_{suffix}.csv", usecols=claim_cols)
        r = pd.read_csv(DATA / f"reimbursements_{suffix}.csv", usecols=reimb_cols).set_index("claim_id")
        expected_ids = np.arange((i-1)*100_000+1, i*100_000+1)
        require(np.array_equal(c.claim_id.to_numpy(), expected_ids), f"Bad claim IDs in batch {i}")
        require(r.index.is_unique and set(r.index) == set(c.loc[c.status == "Approved", "claim_id"]),
                f"Reimbursement link mismatch in batch {i}")
        require(c.status.isin(["Approved", "Rejected", "Pending"]).all()
                and r.reimbursement_status.isin(["Paid", "Awaiting Payment"]).all(),
                "Unexpected status.")
        require(c.policy_violation.isin([0, 1]).all() and c.amount.gt(0).all(), "Invalid claim amount/flag.")
        c["department_id"] = c.employee_id.map(emp.department_id)
        c["department"] = c.department_id.map(dept.department_name)
        c["category"] = c.category_id.map(cats.category_name)
        c["location"] = c.employee_id.map(emp.location)
        require(c[["department", "category", "location"]].notna().all().all(), "Invalid dimension mapping.")
        c["vendor"] = c.vendor_id.map(vendors.vendor_name).fillna("Unknown vendor")
        require(c.loc[c.vendor_id.notna(), "vendor"].ne("Unknown vendor").all(), "Invalid vendor mapping.")
        exp = pd.to_datetime(c.expense_date)
        sub = pd.to_datetime(c.submission_date)
        dec = pd.to_datetime(c.decision_date)
        c["month"] = exp.dt.strftime("%Y-%m")
        c["year"] = exp.dt.year
        require(exp.between("2023-01-01", "2025-12-31").all(), "Invalid analysis date.")
        c["claims"] = 1
        c["claimed_paise"] = paise(c.amount)
        c["approved_count"] = (c.status == "Approved").astype(int)
        c["rejected_count"] = (c.status == "Rejected").astype(int)
        c["pending_count"] = (c.status == "Pending").astype(int)
        c["violation_count"] = c.policy_violation
        payment_status = c.claim_id.map(r.reimbursement_status)
        paid = payment_status == "Paid"
        waiting = payment_status == "Awaiting Payment"
        c["paid_count"] = paid.astype(int)
        c["awaiting_count"] = waiting.astype(int)
        approved = c.claim_id.map(r.approved_amount).fillna(0)
        paid_amount = c.claim_id.map(r.paid_amount).fillna(0)
        c["approved_paise"] = paise(approved)
        c["paid_paise"] = paise(paid_amount)
        c["outstanding_paise"] = paise(approved.where(waiting, 0))
        require((c.approved_paise == c.paid_paise + c.outstanding_paise).all(),
                "Financial reconciliation failed within batch.")
        approval_days = (dec - sub).dt.days
        payment_date = pd.to_datetime(c.claim_id.map(r.payment_date))
        paid_days = (payment_date - sub).dt.days
        require(approval_days[c.approved_count == 1].notna().all()
                and paid_days[paid].notna().all(), "Missing turnaround date.")
        require((approval_days[c.approved_count == 1] >= 0).all()
                and (paid_days[paid] >= 0).all(), "Negative turnaround.")
        c["approval_days_sum"] = approval_days.where(c.approved_count == 1, 0).astype("int64")
        c["paid_days_sum"] = paid_days.where(paid, 0).astype("int64")
        for name, keys in GROUPS.items():
            parts[name].append(aggregate(c, keys))
        # Keep compact numeric arrays for exact distribution, IQR and correlation.
        # We never hold all transaction DataFrames in memory.
        amount_arrays.append(c.amount.to_numpy(dtype="float64"))
        lag_arrays.append((sub - exp).dt.days.to_numpy(dtype="int32"))
        flag_arrays.append(c.policy_violation.to_numpy(dtype="int8"))
        paid_day_arrays.append(paid_days[paid].to_numpy(dtype="int32"))
        print(f"Analyzed batch {i}/5: {len(c):,} claims", flush=True)
        del c, r

    totals = {name: combine(p) for name, p in parts.items()}
    total = totals["annual"].sum()
    counts = manifest["counts"]
    checks = {
        "claims": int(total.claims) == counts["claims"],
        "approved": int(total.approved_count) == counts["approved"],
        "rejected": int(total.rejected_count) == counts["rejected"],
        "pending": int(total.pending_count) == counts["pending"],
        "paid": int(total.paid_count) == counts["paid"],
        "awaiting_payment": int(total.awaiting_count) == counts["awaiting_payment"],
        "policy_violations": int(total.violation_count) == counts["policy_violations"],
        "approved_amount_equals_paid_plus_outstanding":
            int(total.approved_paise) == int(total.paid_paise + total.outstanding_paise),
        "all_group_totals_reconcile": all(t.sum().equals(total) for t in totals.values()),
        "36_months": len(totals["monthly"]) == 36,
    }
    require(all(checks.values()), f"EDA reconciliation failed: {checks}")

    # Budget comparison uses approved reimbursement amounts attributed to
    # the original expense month (commitment basis, not cash payment month).
    bm = budgets[["department_id", "month", "budget_paise"]].merge(
        totals["department_month"].reset_index()[["department_id", "month", "approved_paise"]],
        how="left", on=["department_id", "month"], validate="one_to_one")
    bm["approved_paise"] = bm.approved_paise.fillna(0).astype("int64")
    require(bm.approved_paise.sum() == total.approved_paise, "Budget attribution mismatch.")
    checks["budget_attribution"] = True
    bm["department"] = bm.department_id.map(dept.department_name)
    bd = bm.groupby("department")[["budget_paise", "approved_paise"]].sum()
    def budget_metrics(frame):
        f = frame.copy()
        f["budget_inr"] = f.pop("budget_paise") / 100
        f["approved_inr"] = f.pop("approved_paise") / 100
        f["variance_inr"] = f.budget_inr - f.approved_inr
        f["utilization_pct"] = 100 * ratio(f.approved_inr, f.budget_inr)
        return f

    bd = budget_metrics(bd).sort_values("utilization_pct", ascending=False)
    bm = budget_metrics(bm)
    result = {name: enrich(t).reset_index() for name, t in totals.items()}
    result["annual"]["yoy_claimed_pct"] = result["annual"].sort_values("year").claimed_inr.pct_change() * 100
    monthly = result["monthly"].sort_values("month")
    annual = result["annual"].sort_values("year")
    department = result["department"].sort_values("claimed_inr", ascending=False)
    category = result["category"].sort_values("claimed_inr", ascending=False)
    amount = np.concatenate(amount_arrays)
    lag = np.concatenate(lag_arrays)
    flag = np.concatenate(flag_arrays)
    paid_days = np.concatenate(paid_day_arrays)
    q1, median, q3, p95 = np.percentile(amount, [25, 50, 75, 95])
    upper = q3 + 1.5 * (q3 - q1)
    corr = pd.DataFrame({"claim_amount": amount, "submission_lag_days": lag,
                         "policy_violation": flag}).corr()
    season = monthly.assign(calendar_month=monthly.month.str[-2:]).groupby("calendar_month").claimed_inr.mean()
    distribution = {
        "min_inr": float(amount.min()), "max_inr": float(amount.max()),
        "mean_inr": float(amount.mean()), "std_inr_population": float(amount.std()),
        "q1_inr": float(q1), "median_inr": float(median), "q3_inr": float(q3),
        "p95_inr": float(p95), "iqr_upper_inr": float(upper),
        "above_global_iqr_upper_count": int((amount > upper).sum()),
    }
    summary = {
        "result": "PASS", "source": "V2 synthetic data", "as_of": str(AS_OF.date()),
        "checks": {k: bool(v) for k, v in checks.items()},
        "claims": int(total.claims), "approved": int(total.approved_count),
        "rejected": int(total.rejected_count), "pending": int(total.pending_count),
        "paid": int(total.paid_count), "awaiting_payment": int(total.awaiting_count),
        "policy_violations": int(total.violation_count),
        "claimed_inr": int(total.claimed_paise)/100,
        "approved_inr": int(total.approved_paise)/100,
        "paid_inr": int(total.paid_paise)/100,
        "outstanding_inr": int(total.outstanding_paise)/100,
        "approval_rate_pct": 100 * float(total.approved_count/total.claims),
        "violation_rate_pct": 100 * float(total.violation_count/total.claims),
        "avg_approval_days": float(total.approval_days_sum/total.approved_count),
        "avg_paid_turnaround_days": float(paid_days.mean()),
        "median_paid_turnaround_days": float(np.median(paid_days)),
        "p95_paid_turnaround_days": float(np.percentile(paid_days, 95)),
        "paid_turnaround_above_30_days": int((paid_days > 30).sum()),
        "budget_inr": round(float(bd.budget_inr.sum()), 2),
        "budget_utilization_pct": 100 * float(total.approved_paise/100/bd.budget_inr.sum()),
        "department_months_over_budget": int((bm.variance_inr < 0).sum()),
        "top_department": department.iloc[0].department,
        "top_department_claimed_inr": float(department.iloc[0].claimed_inr),
        "top_category": category.iloc[0].category,
        "top_category_claimed_inr": float(category.iloc[0].claimed_inr),
        "peak_expense_month": monthly.loc[monthly.claimed_inr.idxmax(), "month"],
        "annual_claimed_inr": {str(int(row.year)): float(row.claimed_inr) for row in annual.itertuples()},
        "annual_growth_pct": {str(int(row.year)): round(float(row.yoy_claimed_pct), 4)
                             for row in annual.itertuples() if pd.notna(row.yoy_claimed_pct)},
        "distribution": distribution,
        "budget_basis": "Approved reimbursement amount attributed to original expense month.",
    }

    OUT.mkdir(parents=True, exist_ok=True)
    for name, frame in result.items():
        export(frame, name)
    export(bm, "budget_department_month")
    export(bd.reset_index(), "budget_department")
    export(season.rename("avg_claimed_inr").reset_index(), "seasonality")
    corr.to_csv(OUT / "correlation.csv", float_format="%.4f")
    export(pd.DataFrame([distribution]), "descriptive_statistics")

    sns.set_theme(style="whitegrid", palette="deep")
    blue, green, red = "#3678A5", "#22866A", "#C45656"

    fig, ax = plt.subplots(2, 1, figsize=(12, 8), layout="constrained")
    ax[0].plot(monthly.month, monthly.claimed_inr/CRORE, marker="o", ms=3, color=blue)
    ax[0].set(title="Monthly claimed amount", ylabel="INR crore", xlabel="Expense month")
    ax[0].set_xticks(range(0, 36, 3), monthly.month.iloc[::3], rotation=35)
    ax[1].bar(season.index, season/CRORE, color=green)
    ax[1].set(title="Seasonality: average across 2023–2025", ylabel="INR crore", xlabel="Calendar month")
    save_figure(fig, "expense_trends")

    fig, ax = plt.subplots(1, 2, figsize=(13, 6), layout="constrained")
    d = department.sort_values("claimed_inr")
    ax[0].barh(d.department, d.claimed_inr/CRORE, color=blue)
    ax[0].set(title="Department claimed amounts", xlabel="INR crore")
    b = bd.sort_values("utilization_pct")
    ax[1].barh(b.index, b.utilization_pct, color=[red if v > 100 else green for v in b.utilization_pct])
    ax[1].axvline(100, ls="--", color="black", label="Budget limit")
    ax[1].set(title="Budget utilization (approved basis)", xlabel="Percent")
    ax[1].legend()
    save_figure(fig, "department_budget")

    fig, ax = plt.subplots(1, 2, figsize=(13, 6), layout="constrained")
    ca = category.sort_values("claimed_inr")
    ax[0].barh(ca.category, ca.claimed_inr/CRORE, color=blue)
    ax[0].set(title="Category claimed amounts", xlabel="INR crore")
    ca = category.sort_values("violation_rate_pct")
    ax[1].barh(ca.category, ca.violation_rate_pct, color=red)
    ax[1].set(title="Policy violation rate by category", xlabel="Percent of category claims")
    save_figure(fig, "category_risk")

    fig, ax = plt.subplots(1, 2, figsize=(12, 5), layout="constrained")
    ax[0].bar(["Approved", "Rejected", "Pending"], [total.approved_count, total.rejected_count, total.pending_count],
              color=[green, red, "#D5A33C"])
    ax[0].set(title="Claim decisions", ylabel="Claim count")
    ax[1].hist(paid_days, bins=np.arange(0, paid_days.max()+8, 7), color=blue)
    ax[1].axvline(30, color=red, ls="--", label="Illustrative 30-day threshold")
    ax[1].set(title="Paid reimbursement turnaround", xlabel="Days from submission to payment", ylabel="Paid claims")
    ax[1].legend()
    save_figure(fig, "reimbursement_analysis")

    fig, ax = plt.subplots(1, 2, figsize=(12, 5), layout="constrained")
    ax[0].hist(np.log10(amount), bins=45, color=blue)
    ax[0].set(title="Claim amount distribution (log scale)", xlabel="log10(amount in INR)", ylabel="Claim count")
    sns.heatmap(corr, vmin=-1, vmax=1, center=0, cmap="vlag", annot=True, fmt=".2f", ax=ax[1])
    ax[1].set_title("Pearson correlation (not causation)")
    ax[1].tick_params(axis="x", rotation=25)
    save_figure(fig, "distribution_correlation")

    (OUT / "eda_summary.json").write_text(json.dumps(summary, indent=2)+"\n", encoding="utf-8")
    print(json.dumps(summary, indent=2))
    print(f"EDA CHECKS: {sum(checks.values())}/{len(checks)} PASS")
    print(f"Reports: {OUT}")
    print(f"Elapsed: {time.perf_counter()-start:.1f} seconds")
    print("EDA COMPLETE")


if __name__ == "__main__":
    main()
