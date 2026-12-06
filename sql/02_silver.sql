CREATE OR REPLACE TABLE silver_table
USING DELTA 
LOCATION 'data/silver/silver_table'
AS
  SELECT
    TRY_CAST(`Timestamp` AS TIMESTAMP)          AS timestamp,
    CAST(Asset_ID AS STRING)                    AS asset_id,
    TRY_CAST(Latitude AS DECIMAL(8,4))          AS latitude,
    TRY_CAST(Longitude AS DECIMAL(9,4))         AS longitude,
    TRY_CAST(Inventory_Level AS INT)            AS inventory_level,
    CAST(Shipment_Status AS STRING)             AS shipment_status,
    TRY_CAST(Temperature AS DECIMAL(4,1))       AS temperature,
    Temperature > 30 AS is_hot, 
    TRY_CAST(Humidity AS DECIMAL(5,1))          AS humidity,
    CAST(Traffic_Status AS STRING)              AS traffic_status,
    CASE Traffic_Status 
         WHEN 'Heavy' THEN 2
         WHEN 'Detour' THEN 1
         WHEN 'Clear' THEN 0
    END AS traffic_severity,
    TRY_CAST(Waiting_Time AS INT)               AS waiting_time,
    TRY_CAST(User_Transaction_Amount AS INT)    AS user_transaction_amount,
    TRY_CAST(User_Purchase_Frequency AS INT)    AS user_purchase_frequency,
    CASE WHEN CAST(Logistics_Delay_Reason AS STRING) = 'None' THEN 'Unspecified'
        ELSE Logistics_Delay_Reason 
    END AS logistics_delay_reason_clean,
    TRY_CAST(Asset_Utilization AS DECIMAL(4,1)) AS asset_utilization,
    TRY_CAST(Demand_Forecast AS INT)            AS demand_forecast,
    Inventory_Level < Demand_Forecast AS is_inventory_below_demand,
    CAST(Logistics_Delay AS BOOLEAN)            AS logistics_delay,
    CURRENT_TIMESTAMP()                         AS _silver_ts
from bronze_view;