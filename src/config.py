from pathlib import Path

# Project directory
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Database
DB_PATH = PROJECT_ROOT / "customer_retention.duckdb"

# Dataset
RAW_DATA_PATH = PROJECT_ROOT / "data" / "raw"

# Analytical reference date
REFERENCE_DATE = "2018-09-01"

# Feature lookback window
LOOKBACK_START_DATE = "2017-09-01"
LOOKBACK_MONTHS = 12

# Eligible purchase statuses
ELIGIBLE_ORDER_STATUSES = ["delivered"]

# Revenue definition
REVENUE_DEFINITION = "item_value + freight_value"

# RFM scoring
RFM_QUANTILES = 5


# Phase 4: Cohort Retention and Inactivity Labelling
MODEL_CUTOFF_DATE = "2018-05-31"
OUTCOME_HORIZON_DAYS = 90
OUTCOME_END_DATE = "2018-08-29"
