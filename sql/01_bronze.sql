CREATE OR REPLACE TABLE bronze_table
USING DELTA
LOCATION 'data/bronze/bronze_table'
AS
SELECT
    TRY_CAST(`Timestamp` AS TIMESTAMP)          AS Timestamp,
    CAST(Asset_ID AS STRING)                    AS Asset_ID,
    TRY_CAST(Latitude AS DECIMAL(8,4))          AS Latitude,
    TRY_CAST(Longitude AS DECIMAL(9,4))         AS Longitude,
    TRY_CAST(Inventory_Level AS INT)            AS Inventory_Level,
    CAST(Shipment_Status AS STRING)             AS Shipment_Status,
    TRY_CAST(Temperature AS DECIMAL(4,1))       AS Temperature,
    TRY_CAST(Humidity AS DECIMAL(5,1))          AS Humidity,
    CAST(Traffic_Status AS STRING)              AS Traffic_Status,
    TRY_CAST(Waiting_Time AS INT)               AS Waiting_Time,
    TRY_CAST(User_Transaction_Amount AS INT)    AS User_Transaction_Amount,
    TRY_CAST(User_Purchase_Frequency AS INT)    AS User_Purchase_Frequency,
    CAST(Logistics_Delay_Reason AS STRING)      AS Logistics_Delay_Reason,
    TRY_CAST(Asset_Utilization AS DECIMAL(4,1)) AS Asset_Utilization,
    TRY_CAST(Demand_Forecast AS INT)            AS Demand_Forecast,
    CAST(Logistics_Delay AS BOOLEAN)            AS Logistics_Delay,
    CURRENT_TIMESTAMP()                         AS _ingested_date,
    input_file_name()                           AS _source_file
FROM raw_csv;