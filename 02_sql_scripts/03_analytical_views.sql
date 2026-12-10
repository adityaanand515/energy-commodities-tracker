USE energy_tracker;

-- ============================================================
-- VIEW 1: Daily Returns, Rolling Averages & WoW/MoM % Change
-- ============================================================
CREATE OR REPLACE VIEW vw_price_momentum AS
WITH base_prices AS (
    SELECT 
        p.trade_date,
        c.contract_code,
        cm.commodity_name,
        cm.category,
        cm.unit,
        r.region_name,
        r.benchmark_hub,
        p.close_price,
        LAG(p.close_price, 1) OVER (PARTITION BY p.contract_id ORDER BY p.trade_date) AS prev_day_price,
        LAG(p.close_price, 5) OVER (PARTITION BY p.contract_id ORDER BY p.trade_date) AS prev_week_price,
        LAG(p.close_price, 21) OVER (PARTITION BY p.contract_id ORDER BY p.trade_date) AS prev_month_price,
        AVG(p.close_price) OVER (
            PARTITION BY p.contract_id ORDER BY p.trade_date 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS ma_7_day,
        AVG(p.close_price) OVER (
            PARTITION BY p.contract_id ORDER BY p.trade_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) AS ma_30_day
    FROM fact_spot_prices p
    JOIN dim_contracts c ON p.contract_id = c.contract_id
    JOIN dim_commodities cm ON c.commodity_id = cm.commodity_id
    JOIN dim_regions r ON c.region_id = r.region_id
)
SELECT 
    trade_date,
    YEAR(trade_date) AS trade_year,
    CONCAT(YEAR(trade_date), '-Q', QUARTER(trade_date)) AS year_quarter,
    contract_code,
    commodity_name,
    category,
    unit,
    region_name,
    benchmark_hub,
    close_price,
    ROUND(ma_7_day, 2) AS ma_7_day,
    ROUND(ma_30_day, 2) AS ma_30_day,
    ROUND(((close_price - prev_day_price) / NULLIF(ABS(prev_day_price), 0)) * 100, 2) AS daily_return_pct,
    ROUND(((close_price - prev_week_price) / NULLIF(ABS(prev_week_price), 0)) * 100, 2) AS wow_change_pct,
    ROUND(((close_price - prev_month_price) / NULLIF(ABS(prev_month_price), 0)) * 100, 2) AS mom_change_pct
FROM base_prices;

-- ============================================================
-- VIEW 2: Abnormal Price Spike & Volatility Detector (Z-Score)
-- ============================================================
CREATE OR REPLACE VIEW vw_volatility_anomalies AS
WITH rolling_stats AS (
    SELECT 
        trade_date,
        trade_year,
        year_quarter,
        contract_code,
        commodity_name,
        region_name,
        close_price,
        daily_return_pct,
        AVG(daily_return_pct) OVER (
            PARTITION BY contract_code ORDER BY trade_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) AS avg_30d_return,
        STDDEV(daily_return_pct) OVER (
            PARTITION BY contract_code ORDER BY trade_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) AS std_30d_return
    FROM vw_price_momentum
    WHERE daily_return_pct IS NOT NULL
)
SELECT 
    trade_date,
    trade_year,
    year_quarter,
    contract_code,
    commodity_name,
    region_name,
    close_price,
    daily_return_pct,
    ROUND(std_30d_return, 2) AS rolling_30d_volatility,
    ROUND((daily_return_pct - avg_30d_return) / NULLIF(std_30d_return, 0), 2) AS z_score,
    CASE 
        WHEN ABS((daily_return_pct - avg_30d_return) / NULLIF(std_30d_return, 0)) >= 2.0 
        THEN 'Abnormal Spike'
        ELSE 'Normal'
    END AS spike_flag
FROM rolling_stats;

-- ============================================================
-- VIEW 3: Quarterly Moving Average Shift Summary
-- ============================================================
CREATE OR REPLACE VIEW vw_quarterly_summary AS
SELECT 
    trade_year,
    year_quarter,
    commodity_name,
    region_name,
    ROUND(AVG(close_price), 2) AS avg_close_price,
    ROUND(AVG(ma_30_day), 2) AS avg_30d_ma,
    ROUND(MAX(close_price) - MIN(close_price), 2) AS quarterly_price_spread,
    SUM(CASE WHEN ABS(daily_return_pct) >= 4.0 THEN 1 ELSE 0 END) AS high_volatility_days
FROM vw_price_momentum
GROUP BY trade_year, year_quarter, commodity_name, region_name;

-- Verification Check: Preview Top 10 Abnormal Spikes since 2021
SELECT trade_date, commodity_name, close_price, daily_return_pct, z_score
FROM vw_volatility_anomalies
WHERE spike_flag = 'Abnormal Spike' AND trade_year >= 2021
ORDER BY ABS(z_score) DESC
LIMIT 10;