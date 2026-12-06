# Logistics Delay Medallion Pipeline

End-to-end data pipeline on a Medallion architecture (Bronze → Silver → Gold), built locally with PySpark + Delta Lake. 

## Architecture

### Medallion Layers
- **Bronze**: Raw CSV → Delta, typed casts, no transformations. 1000 rows.
- **Silver**: Enriched Delta. Adds `is_hot`, `traffic_severity`, `logistics_delay_reason_clean`, and `is_inventory_below_demand`. Still 1000 rows.
- **Gold**: 4 aggregated tables, each answering specific business questions:
  - `gold_delay_reason` (per reason) → Answers: Most common delay reason.
  - `gold_traffic_conditions` (per traffic status) → Answers: Average waiting time by traffic condition.
  - `gold_asset_risk` (per truck) → Answers: Which trucks have low inventory vs high demand.
  - `gold_temp_delay` (per temp band) → Answers: Does high temp correlate with mechanical delays?

### Why these choices
- **Bronze** kept external (`LOCATION`) so it's inspectable and rebuildable.
- **Silver** casts are redundant but kept for defensive clarity.
- **`'None'`** in delay reason was investigated and confirmed a valid category, not a null sentinel — kept as `'Unspecified'`.

## Business Questions Answered

1. What is the most common reason for a logistics delay?
2. What is the average waiting time for trucks based on traffic status (Heavy, Clear, Detour)?
3. Which trucks currently have an Inventory Level lower than the Demand Forecast?
4. Does high temperature (>30°C) correlate with a higher rate of Mechanical failures?

## Data Quality Findings

1. **The 'None' Hypothesis (Debunked):** 263 of the 1000 rows (26.3%) have the literal string 'None' in `Logistics_Delay_Reason`. Initial inspection flagged this as a potential null sentinel. A cross-tabulation against `Logistics_Delay` showed 'None' occurring under both delayed (147) and not-delayed (116) shipments, at the same rate as the other reason categories. This disproves the null-sentinel hypothesis — 'None' is a valid fourth category, and no imputation was applied.

2. **Synthetic Data Limitation:** All four reasons (Weather, Traffic, Mechanical, None) are spread roughly evenly across both delay values. There is no correlation between reason and delay outcome. The dataset is synthetic, meaning `Logistics_Delay_Reason` is essentially random with respect to `Logistics_Delay`. While the pipeline successfully calculates delay rates by reason, the data itself cannot be used to infer real-world causation.

3. **Timestamp Uniqueness:** 1000 rows, 1000 unique timestamps, 10 assets (each with ~100 events). No duplicates exist in the Bronze layer.

## Column Dictionary

| Layer | Column | Type | Description | Derived from |
| :--- | :--- | :--- | :--- | :--- |
| silver | is_hot | boolean | Temperature > 30°C | temperature |
| silver | traffic_severity | int | Heavy=2, Detour=1, Clear=0 | traffic_status |
| silver | logistics_delay_reason_clean | string | Cleans 'None' to 'Unspecified' | Logistics_Delay_Reason |
| silver | is_inventory_below_demand | boolean | Inventory_Level < Demand_Forecast | Inventory_Level, Demand_Forecast |
| gold | delay_rate_pct | decimal | % of shipments delayed grouped by traffic status | AVG(logistics_delay)*100 |

## Project Structure
```text
logistics-delay-medallion-pipeline/
├── data/
│   ├── 00_raw/                     # source CSV
│   ├── 01_bronze/                  # Delta
│   ├── 02_silver/                  # Delta
│   └── 03_gold/                    # Delta 
├── sql/
│   ├── 01_bronze.sql
│   ├── 02_silver.sql
│   └── 03_gold.sql                 # 4 gold models
├── src/
│   ├── 00_spark_session.py
│   ├── 01_bronze.py
│   ├── 02_silver.py
│   ├── 03_gold.py
│   └── run_pipeline.py             # one command, rebuilds everything
├── docs/
│   ├── data_dictionary.md       
│   ├── metrics.md              
│   ├── business_answers.md      
│   ├── data_quality.md
│   └── architecture.md
├── tests/
│   └── test_pipeline.py         
├── requirements.txt
└── README.md
```