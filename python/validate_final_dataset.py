
import csv
import json
from pathlib import Path

# --------------------------------------------------
# PROJECT CONFIGURATION
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = PROJECT_ROOT / "data" / "final"
MANIFEST_PATH = DATA_DIR / "manifest.json"

EXPECTED_CLAIMS = 500_000
EXPECTED_EMPLOYEES = 30_000
EXPECTED_BATCHES = 5


def require(condition, message):
    """Stop execution when a validation rule fails."""
    if not condition:
        raise ValueError(message)


# --------------------------------------------------
# READ AND VALIDATE MANIFEST
# --------------------------------------------------

require(DATA_DIR.is_dir(), "Final dataset directory not found.")

require(
    MANIFEST_PATH.is_file(),
    "Manifest not found. Dataset generation may be incomplete."
)

with MANIFEST_PATH.open("r", encoding="utf-8") as file:
    manifest = json.load(file)

require(manifest["validation"] == "passed",
        "Generator validation failed.")

require(manifest["rows"] == EXPECTED_CLAIMS,
        "Incorrect claim configuration.")

require(manifest["employees"] == EXPECTED_EMPLOYEES,
        "Incorrect employee configuration.")

require(manifest["vendors"] == 2000,
        "Incorrect vendor configuration.")

require(manifest["seed"] == 42,
        "Unexpected random seed.")

require(manifest["batch_size"] == 100_000,
        "Incorrect batch size.")

require(manifest["labels_included"],
        "Anomaly labels are missing.")

counts = manifest["counts"]


# --------------------------------------------------
# EXPECTED DATASET TABLES
# --------------------------------------------------

tables = {
    "claims": ("claims_*.csv", EXPECTED_CLAIMS, 5),
    "reimbursements": (
        "reimbursements_*.csv",
        counts["approved"],
        5
    ),
    "employees": ("employees.csv", 30_000, 1),
    "vendors": ("vendors.csv", 2_000, 1),
    "departments": ("departments.csv", 10, 1),
    "categories": ("categories.csv", 9, 1),
    "dates": ("dates.csv", 1_186, 1),
    "budgets": ("budgets.csv", 360, 1),
    "anomaly_labels": ("anomaly_labels_*.csv", 2_500, 5),
}


# --------------------------------------------------
# CSV ROW COUNT FUNCTION
# --------------------------------------------------

def count_csv_rows(path):
    """Count CSV records without loading the full file."""

    with path.open(
        mode="r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.reader(file)

        header = next(reader, None)

        require(
            header is not None,
            f"Missing CSV header: {path.name}"
        )

        row_count = 0

        for row in reader:
            require(
                len(row) == len(header),
                f"Malformed CSV record in {path.name}"
            )
            row_count += 1

        return row_count


# --------------------------------------------------
# VALIDATION HEADER
# --------------------------------------------------

print("=" * 85)
print("FINAL DATASET VALIDATION")
print("=" * 85)

print(f"Dataset: {DATA_DIR}")
print(f"Generator version: {manifest['generator_version']}")
print(f"Random seed: {manifest['seed']}")

print("-" * 85)

print(
    f"{'Table':<22}"
    f"{'Files':>8}"
    f"{'Expected':>15}"
    f"{'Actual':>15}"
    f"{'Status':>12}"
)

print("-" * 85)


# --------------------------------------------------
# INDEPENDENT TABLE VALIDATION
# --------------------------------------------------

passed_checks = 0
failed_checks = 0

expected_total = 0
actual_total = 0

for table, (pattern, expected_rows, expected_files) in tables.items():

    files = sorted(DATA_DIR.glob(pattern))

    actual_rows = sum(
        count_csv_rows(path)
        for path in files
    )

    expected_total += expected_rows
    actual_total += actual_rows

    passed = (
        len(files) == expected_files
        and actual_rows == expected_rows
    )

    status = "PASS" if passed else "FAIL"

    if passed:
        passed_checks += 1
    else:
        failed_checks += 1

    print(
        f"{table:<22}"
        f"{len(files):>8}"
        f"{expected_rows:>15,}"
        f"{actual_rows:>15,}"
        f"{status:>12}"
    )


# --------------------------------------------------
# MANIFEST RECONCILIATION
# --------------------------------------------------

require(
    counts["approved"]
    + counts["rejected"]
    + counts["pending"]
    == EXPECTED_CLAIMS,
    "Claim status totals do not reconcile."
)

require(
    counts["paid"]
    + counts["awaiting_payment"]
    == counts["approved"],
    "Reimbursement status totals do not reconcile."
)

require(
    counts["reimbursements"] == counts["approved"],
    "Approved and reimbursement counts do not match."
)


# --------------------------------------------------
# FINAL RESULT
# --------------------------------------------------

print("-" * 85)

print(f"Expected total records : {expected_total:,}")
print(f"Actual total records   : {actual_total:,}")
print(f"Tables validated       : {len(tables)}")
print(f"Passed checks          : {passed_checks}")
print(f"Failed checks          : {failed_checks}")

print("-" * 85)

if failed_checks > 0:
    raise SystemExit("FINAL DATASET VALIDATION: FAILED")

print("FINAL DATASET VALIDATION: PASSED")
print("=" * 85)

