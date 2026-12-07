-- =====================================================================
-- BUSINESS QUESTION 1: 
-- What is the most common reason for a logistics delay, 
-- and does weather/traffic make it worse? 
-- Which delay reason results in the highest average delay count?
-- =====================================================================
CREATE OR REPLACE TABLE gold_delay_by_reason 
USING DELTA 
LOCATION 'data/03_gold/gold_delay_by_reason'
AS
  SELECT
    logistics_delay_reason_clean,
    traffic_status,
    is_hot,
    COUNT(*) AS total_delay_occurrences
FROM silver_table
WHERE logistics_delay = true
GROUP BY logistics_delay_reason_clean, traffic_status, is_hot
ORDER BY total_delay_occurrences DESC;


-- =====================================================================
-- BUSINESS QUESTION 2: 
-- What is the average waiting time for trucks based on traffic status? 
-- How much extra waiting time do trucks accumulate when traffic is heavy 
-- compared to clear traffic?
-- =====================================================================
CREATE OR REPLACE TABLE gold_traffic_wait_times
USING DELTA
LOCATION 'data/03_gold/gold_traffic_wait_times'
AS
  SELECT
    traffic_status,
    COUNT(*) AS total_truck_events,
    ROUND(AVG(waiting_time), 2) AS avg_waiting_time_minutes,
    MAX(waiting_time) AS max_waiting_time_minutes
FROM silver_table
GROUP BY traffic_status
ORDER BY avg_waiting_time_minutes DESC;


-- =====================================================================
-- BUSINESS QUESTION 3: 
-- Does high temperature (>30 degrees celcius) correlate with a higher rate 
-- of Mechanical failures?
-- =====================================================================
CREATE OR REPLACE TABLE gold_weather_mechanical_impact
USING DELTA
LOCATION 'data/03_gold/gold_weather_mechanical_impact'
AS
  SELECT
    is_hot,
    logistics_delay_reason_clean,
    COUNT(*) AS total_mechanical_issues
FROM silver_table
WHERE temperature > 30 
  AND logistics_delay_reason_clean = 'Mechanical'
GROUP BY is_hot, logistics_delay_reason_clean;


-- =====================================================================
-- BUSINESS QUESTION 4: 
-- Which trucks currently have an Inventory Level lower than the 
-- Demand Forecast? (Which trucks are carrying low inventory 
-- while facing high demand?)
-- =====================================================================
CREATE OR REPLACE TABLE gold_inventory_crisis_alerts
USING DELTA
LOCATION 'data/03_gold/gold_inventory_crisis_alerts'
AS
  SELECT
    asset_id,
    inventory_level,
    demand_forecast,
    (demand_forecast - inventory_level) AS shortfall_units
FROM silver_table
WHERE inventory_level < demand_forecast
ORDER BY shortfall_units DESC;