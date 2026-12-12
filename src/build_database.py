from pathlib import Path
import os
import sys
import duckdb

PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Make project root the working directory
os.chdir(PROJECT_ROOT)

# Import central configuration
sys.path.insert(0, str(PROJECT_ROOT / "src"))
from config import (
    DB_PATH,
    RAW_DATA_PATH,
    REFERENCE_DATE,
    LOOKBACK_START_DATE,
    MODEL_CUTOFF_DATE,
    OUTCOME_HORIZON_DAYS,
    OUTCOME_END_DATE,
)

SQL_DIR = PROJECT_ROOT / "sql"

required_files = [
    "olist_orders_dataset.csv",
    "olist_customers_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "product_category_name_translation.csv"
]

missing_files = [
    filename
    for filename in required_files
    if not (RAW_DIR := RAW_DATA_PATH / filename).exists()
]

if missing_files:
    raise FileNotFoundError(
        f"Missing raw CSV files: {missing_files}"
    )

con = duckdb.connect(str(DB_PATH))
print("Connected to:", DB_PATH)

# Execute base SQL transformations in order
scripts = [
    "00_database_setup.sql",
    "01_staging.sql",
    "02_core_model.sql"
]

for script in scripts:
    print(f"\nExecuting: {script}")
    sql = (SQL_DIR / script).read_text(encoding="utf-8")
    con.execute(sql)
    print("Completed:", script)

# Store Phase 3 RFM configuration inside the database
con.execute("""
    CREATE OR REPLACE TABLE analytics.project_config AS
    SELECT
        CAST(? AS DATE) AS reference_date,
        CAST(? AS DATE) AS lookback_start_date
""", [REFERENCE_DATE, LOOKBACK_START_DATE])

# Store Phase 4 Inactivity configuration inside the database
con.execute("""
    CREATE OR REPLACE TABLE analytics.inactivity_config AS
    SELECT
        CAST(? AS DATE) AS model_cutoff_date,
        CAST(? AS DATE) AS outcome_end_date,
        CAST(? AS INTEGER) AS outcome_horizon_days
""", [
    MODEL_CUTOFF_DATE,
    OUTCOME_END_DATE,
    OUTCOME_HORIZON_DAYS
])

print("\nAnalytical configurations stored.")

# Build analytical customer features, cohort retention, inactivity labels, and QA
scripts = [
    "03_customer_features.sql",
    "04_cohort_retention.sql",
    "06_inactivity_labels.sql",
    "07_customer_model_features.sql",
    "08_retention_prioritisation.sql",
    "05_quality_checks.sql"
]


for script in scripts:
    print(f"\nExecuting: {script}")
    sql = (SQL_DIR / script).read_text(encoding="utf-8")
    con.execute(sql)
    print("Completed:", script)

print("\nDatabase build completed successfully.")
con.close()