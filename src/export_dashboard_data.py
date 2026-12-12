"""Build and export validated, aggregated Power BI reporting data.

Run from the project root:
    python src/export_dashboard_data.py

The script executes sql/09_dashboard_data_preparation.sql, validates key
project totals, and writes powerbi/dashboard_data.xlsx. It intentionally
exports aggregated tables rather than the 93k-row customer action list.
"""

from pathlib import Path
import sys

import duckdb
import pandas as pd
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.table import Table, TableStyleInfo

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DB_PATH = PROJECT_ROOT / "customer_retention.duckdb"
SQL_PATH = PROJECT_ROOT / "sql" / "09_dashboard_data_preparation.sql"
OUTPUT_DIR = PROJECT_ROOT / "powerbi"
OUTPUT_PATH = OUTPUT_DIR / "dashboard_data.xlsx"

# Reconciliations from the signed-off project analysis.
EXPECTED = {
    "delivered_orders": 96_478,
    "delivered_customers": 93_358,
    "delivered_gross_revenue": 15_419_773.75,
    "delivered_item_revenue": 13_221_498.11,
    "delivered_freight_revenue": 2_198_275.64,
    "rfm_customer_count": 93_358,
    "customers_with_lookback_orders": 72_247,
    "rfm_lookback_gross_revenue": 11_900_221.76,
    "labelled_customer_count": 75_387,
    "repeat_purchase_customers": 419,
    "inactive_customers": 74_968,
}

# Metrics are transcribed from the completed Phase 5 test evaluation.
# They are model-evaluation results, not live predictions or deployment claims.
MODEL_PERFORMANCE = pd.DataFrame([
    {
        "model": "Majority-class baseline",
        "accuracy": 0.9944,
        "precision": None,
        "recall": 0.0000,
        "roc_auc": None,
        "average_precision": 0.0056,
        "test_sample_size": 15078,
        "test_repeat_customers": 84,
        "interpretation": "Predicts no repeat purchasers; high accuracy is misleading under severe class imbalance.",
    },
    {
        "model": "Logistic Regression",
        "accuracy": 0.5786,
        "precision": 0.0068,
        "recall": 0.5119,
        "roc_auc": 0.5684,
        "average_precision": 0.0253,
        "test_sample_size": 15078,
        "test_repeat_customers": 84,
        "interpretation": "Most promising tested model, but very low precision means it is not deployment-ready.",
    },
    {
        "model": "Random Forest",
        "accuracy": 0.9194,
        "precision": 0.0044,
        "recall": 0.0595,
        "roc_auc": 0.4661,
        "average_precision": 0.0073,
        "test_sample_size": 15078,
        "test_repeat_customers": 84,
        "interpretation": "Weak test performance; does not outperform the majority baseline on average precision.",
    },
])


def assert_close(actual, expected, label, tolerance=0.02):
    if pd.isna(actual) or abs(float(actual) - float(expected)) > tolerance:
        raise ValueError(
            f"Validation failed for {label}: expected {expected:,.2f}, "
            f"received {actual!r}. No workbook was exported."
        )


def add_excel_table(ws, table_name):
    """Format a populated worksheet range as a native Excel table."""
    if ws.max_row < 2 or ws.max_column < 1:
        return
    ref = f"A1:{get_column_letter(ws.max_column)}{ws.max_row}"
    table = Table(displayName=table_name, ref=ref)
    table.tableStyleInfo = TableStyleInfo(
        name="TableStyleMedium2",
        showFirstColumn=False,
        showLastColumn=False,
        showRowStripes=True,
        showColumnStripes=False,
    )
    ws.add_table(table)
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ref
    for col_cells in ws.columns:
        max_len = max(len(str(c.value)) if c.value is not None else 0 for c in col_cells)
        ws.column_dimensions[get_column_letter(col_cells[0].column)].width = min(max(max_len + 2, 12), 52)


def main():
    if not DB_PATH.exists():
        raise FileNotFoundError(f"DuckDB database not found: {DB_PATH}")
    if not SQL_PATH.exists():
        raise FileNotFoundError(f"SQL preparation script not found: {SQL_PATH}")

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(DB_PATH))
    try:
        con.execute(SQL_PATH.read_text(encoding="utf-8"))

        kpi = con.execute("SELECT * FROM dashboard.customer_kpis").df()
        if len(kpi) != 1:
            raise ValueError(f"Expected one KPI snapshot row, found {len(kpi)}")
        row = kpi.iloc[0]
        for field, expected in EXPECTED.items():
            assert_close(row[field], expected, field)

        segments = con.execute("SELECT * FROM dashboard.segment_summary ORDER BY customer_count DESC").df()
        monthly = con.execute("SELECT * FROM dashboard.monthly_revenue ORDER BY order_month").df()
        cohorts = con.execute("SELECT * FROM dashboard.cohort_retention ORDER BY cohort_month, period_number").df()
        actions = con.execute("SELECT * FROM dashboard.retention_action_summary ORDER BY candidate_customers DESC").df()

        if int(segments["customer_count"].sum()) != EXPECTED["rfm_customer_count"]:
            raise ValueError("Segment customer counts do not reconcile to the RFM population.")
        assert_close(segments["segment_monetary_value"].sum(), EXPECTED["rfm_lookback_gross_revenue"], "segment monetary value total")
        if int(cohorts.shape[0]) != 278:
            raise ValueError(f"Expected 278 cohort-period rows, found {cohorts.shape[0]}")
        if int(cohorts["cohort_month"].nunique()) != 23:
            raise ValueError("Cohort count does not match the validated 23 cohorts.")
        if int(actions["candidate_customers"].sum()) != EXPECTED["rfm_customer_count"]:
            raise ValueError("Aggregated retention action candidates do not reconcile to the RFM population.")
        if len(monthly) == 0:
            raise ValueError("Monthly revenue table is empty.")

        # Data dictionary / scope notes are included in the workbook itself.
        notes = pd.DataFrame([
            ["MonthlyRevenue", "Full delivered-order dataset", "Monthly revenue uses item value + freight; delivered orders only."],
            ["SegmentSummary", "12-month RFM lookback: 2017-09-01 to 2018-08-31", "Frequency and monetary value are lookback measures, not lifetime measures."],
            ["CohortRetention", "All delivered orders", "Calendar-month customer activity; period 0 is 100%; retention is not cumulative."],
            ["RetentionActions", "12-month RFM segment population", "Aggregated action candidates only; no customer identifiers are exported."],
            ["CustomerKPIs", "Multiple explicitly stated populations", "Do not compare the 93,358 RFM customers with the 75,387 labelled model population as if they were the same cohort."],
            ["ModelPerformance", "Stratified holdout test set", "84 repeat purchasers among 15,078 test observations; severe class imbalance. Metrics are historical evaluation results, not production predictions."],
            ["Observed90dRepeatPurchaseRate", "75,387 customers; cutoff 2018-05-31; outcome through 2018-08-29", "419 / 75,387 = approximately 0.56%; not a universal or current repeat-purchase rate."],
            ["Currency", "Brazilian real (R$)", "Olist source monetary amounts are in Brazilian real."],
        ], columns=["table_or_metric", "population_or_period", "interpretation_note"])

        sheets = {
            "MonthlyRevenue": monthly,
            "SegmentSummary": segments,
            "CohortRetention": cohorts,
            "RetentionActions": actions,
            "CustomerKPIs": kpi,
            "ModelPerformance": MODEL_PERFORMANCE,
            "ReadMe": notes,
        }

        with pd.ExcelWriter(OUTPUT_PATH, engine="openpyxl", date_format="yyyy-mm-dd", datetime_format="yyyy-mm-dd") as writer:
            for sheet_name, frame in sheets.items():
                frame.to_excel(writer, sheet_name=sheet_name, index=False)
            for sheet_name, table_name in [
                ("MonthlyRevenue", "tblMonthlyRevenue"),
                ("SegmentSummary", "tblSegmentSummary"),
                ("CohortRetention", "tblCohortRetention"),
                ("RetentionActions", "tblRetentionActions"),
                ("CustomerKPIs", "tblCustomerKPIs"),
                ("ModelPerformance", "tblModelPerformance"),
                ("ReadMe", "tblReadMe"),
            ]:
                add_excel_table(writer.book[sheet_name], table_name)

        print("Dashboard data export completed successfully.")
        print(f"Workbook: {OUTPUT_PATH}")
        print(f"Sheets: {', '.join(sheets.keys())}")
        print("Validation: delivered totals, RFM population/value, model labels, segment totals, cohort rows and action candidates passed.")

    finally:
        con.close()


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        raise
