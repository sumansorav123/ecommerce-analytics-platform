
from pathlib import Path
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parent.parent
OUTPUT_DIR = PROJECT_ROOT / "data" / "analytics"

expected = {
    "monthly_sales.csv": 24,
    "product_category.csv": 72,
    "customer_segments.csv": 2,
    "seller_performance.csv": 3095,
    "delivery_by_state.csv": 27,
    "review_distribution.csv": 5,
}

print("\nANALYTICS EXPORT VALIDATION")
print("=" * 45)

passed = 0
failed = 0

for filename, expected_rows in expected.items():

    file_path = OUTPUT_DIR / filename

    if not file_path.exists():
        print(f"FAIL: {filename} - File missing")
        failed += 1
        continue

    df = pd.read_csv(file_path)

    if len(df) == expected_rows and not df.empty:
        print(f"PASS: {filename} - {len(df)} rows")
        passed += 1
    else:
        print(
            f"FAIL: {filename} - "
            f"Expected {expected_rows}, found {len(df)}"
        )
        failed += 1

print("=" * 45)
print(f"PASSED: {passed}")
print(f"FAILED: {failed}")

if failed == 0:
    print("ALL EXPORT CHECKS PASSED!")
else:
    raise SystemExit("Some export checks failed.")
