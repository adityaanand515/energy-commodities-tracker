USE energy_tracker;

-- Clear fact table if re-running
TRUNCATE TABLE fact_spot_prices;

-- 1. Load WTI Crude (Contract 101)
INSERT INTO fact_spot_prices (contract_id, trade_date, close_price)
SELECT 
    101, 
    STR_TO_DATE(TRIM(observation_date), '%Y-%m-%d'), 
    CAST(TRIM(REPLACE(DCOILWTICO, '\r', '')) AS DECIMAL(10,2))
FROM stg_wti
WHERE TRIM(REPLACE(DCOILWTICO, '\r', '')) NOT IN ('', '.') 
  AND DCOILWTICO IS NOT NULL;

-- 2. Load Brent Crude (Contract 102)
INSERT INTO fact_spot_prices (contract_id, trade_date, close_price)
SELECT 
    102, 
    STR_TO_DATE(TRIM(observation_date), '%Y-%m-%d'), 
    CAST(TRIM(REPLACE(DCOILBRENTEU, '\r', '')) AS DECIMAL(10,2))
FROM stg_brent
WHERE TRIM(REPLACE(DCOILBRENTEU, '\r', '')) NOT IN ('', '.') 
  AND DCOILBRENTEU IS NOT NULL;

-- 3. Load Henry Hub Gas (Contract 103)
INSERT INTO fact_spot_prices (contract_id, trade_date, close_price)
SELECT 
    103, 
    STR_TO_DATE(TRIM(observation_date), '%Y-%m-%d'), 
    CAST(TRIM(REPLACE(DHHNGSP, '\r', '')) AS DECIMAL(10,2))
FROM stg_gas
WHERE TRIM(REPLACE(DHHNGSP, '\r', '')) NOT IN ('', '.') 
  AND DHHNGSP IS NOT NULL;

-- 4. Load US Gulf Gasoline (Contract 104)
INSERT INTO fact_spot_prices (contract_id, trade_date, close_price)
SELECT 
    104, 
    STR_TO_DATE(TRIM(observation_date), '%Y-%m-%d'), 
    CAST(TRIM(REPLACE(DGASUSGULF, '\r', '')) AS DECIMAL(10,2))
FROM stg_gasoline
WHERE TRIM(REPLACE(DGASUSGULF, '\r', '')) NOT IN ('', '.') 
  AND DGASUSGULF IS NOT NULL;

-- 5. Verification Check
SELECT 
    c.contract_code,
    COUNT(*) AS total_trading_days,
    MIN(f.trade_date) AS start_date,
    MAX(f.trade_date) AS end_date
FROM fact_spot_prices f
JOIN dim_contracts c ON f.contract_id = c.contract_id
GROUP BY c.contract_code;