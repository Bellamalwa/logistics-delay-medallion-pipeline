Total rows 1000
Total colums (Timestamp	Asset_ID, Latitude, Longitude, Inventory_Level, Shipment_Status, Temperature, Humidity, Traffic_Status,	Waiting_Time, User_Transaction_Amount, User_Purchase_Frequency, Logistics_Delay_Reason, Asset_Utilization, Demand_Forecast, Logistics_Delay)
|total_rows|distinct_timestamps|distinct_assets|
+----------+-------------------+---------------+
|      1000|               1000|             10|
Every timestamp is unique across the entire table,For every single asset, events == distinct_timestamps. So each asset has one event per timestamp, and no asset has two events at the same instant.
bronze data has zero duplicates — not by coincidence, but because of how the dataset was generated: 1000 rows, 1000 unique timestamps, 10 assets × ~100 events each. That's clean, expected data. 
263 of the 1000 rows (26.3%) have the literal string 'None' in Logistics_Delay_Reason. This is not a SQL NULL — it's a 4-character string. This is the real data-quality issue in bronze, and now it's quantified.
'None' appears with Logistics_Delay = 1 too — 147 times. If 'None' meant "no delay," it could never co-occur with Logistics_Delay = 1. It does, heavily. So 'None' does not mean "not delayed."
All four reasons are spread roughly evenly across both delay values. Weather, Traffic, Mechanical Failure, and None each appear ~100–150 times under both 0 and 1. There's no correlation between reason and delay outcome at all.
Logistics_Delay_Reason is essentially random with respect to Logistics_Delay. It looks like a synthetic/generated column that was assigned independently, and 'None' is just a fourth category label sitting alongside Weather/Traffic/Mechanical Failure — not a sentinel for missing data, not a null.


Initial inspection flagged 'None' (263 rows) as a potential null sentinel in Logistics_Delay_Reason. A cross-tabulation against Logistics_Delay showed 'None' occurring under both delayed (147) and not-delayed (116) shipments, at the same rate as the other reason categories. This disproves the null-sentinel hypothesis — 'None' is a valid fourth category, and no imputation or nullification was applied."
