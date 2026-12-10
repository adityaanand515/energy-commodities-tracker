USE energy_tracker;

-- 1. Export Price Momentum (2021–2026)
SELECT 'trade_date','trade_year','year_quarter','contract_code','commodity_name','category','unit','region_name','benchmark_hub','close_price','ma_7_day','ma_30_day','daily_return_pct','wow_change_pct','mom_change_pct'
UNION ALL
SELECT trade_date, trade_year, year_quarter, contract_code, commodity_name, category, unit, region_name, benchmark_hub,
       close_price, IFNULL(ma_7_day,''), IFNULL(ma_30_day,''), IFNULL(daily_return_pct,''), IFNULL(wow_change_pct,''), IFNULL(mom_change_pct,'')
FROM vw_price_momentum
WHERE trade_year >= 2021
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 9.7/Uploads/export_price_momentum.csv'
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n';

-- 2. Export Volatility Anomalies (2021–2026)
SELECT 'trade_date','trade_year','year_quarter','contract_code','commodity_name','region_name','close_price','daily_return_pct','rolling_30d_volatility','z_score','spike_flag'
UNION ALL
SELECT trade_date, trade_year, year_quarter, contract_code, commodity_name, region_name,
       close_price, IFNULL(daily_return_pct,''), IFNULL(rolling_30d_volatility,''), IFNULL(z_score,''), spike_flag
FROM vw_volatility_anomalies
WHERE trade_year >= 2021
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 9.7/Uploads/export_volatility_anomalies.csv'
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n';

-- 3. Export Quarterly Summary (2021–2026)
SELECT 'trade_year','year_quarter','commodity_name','region_name','avg_close_price','avg_30d_ma','quarterly_price_spread','high_volatility_days'
UNION ALL
SELECT trade_year, year_quarter, commodity_name, region_name,
       avg_close_price, avg_30d_ma, quarterly_price_spread, high_volatility_days
FROM vw_quarterly_summary
WHERE trade_year >= 2021
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 9.7/Uploads/export_quarterly_summary.csv'
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n';