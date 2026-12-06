# Architecture

## Medallion Layers
- **Bronze**: Raw CSV → Delta, typed casts, no transformations. 1000 rows.
- **Silver**: Enriched Delta. Adds `is_hot`, `traffic_severity`, `logistics_delay_reason_clean`, `is_inventory_below_demand`. Still 1000 rows.
- **Gold**: 4 aggregated tables, each at a specific grain:
  - `gold_delay_reason` (per reason) → Q1a, Q5
  - `gold_traffic_conditions` (per traffic status) → Q1b, Q2, Q3
  - `gold_asset_risk` (per truck) → Q4, Q7
  - `gold_temp_delay` (per temp band) → Q6

## Why these choices
- Bronze kept external (LOCATION) so it's inspectable and rebuildable.
- Silver casts are redundant but kept for defensive clarity.
- `'None'` in delay reason was investigated and confirmed a valid category, not a null sentinel — kept as `'Unspecified'`.