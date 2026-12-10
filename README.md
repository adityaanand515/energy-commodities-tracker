# Commodities & Energy Volatility Tracker

A MySQL and Excel tracker for 2021–2026 FRED commodity-price data across four benchmarks: Brent Crude Oil, WTI Crude Oil, Henry Hub Natural Gas, and US Gulf Coast Gasoline.

## What it includes

- SQL schema, data cleaning/loading, analytical views, and CSV export scripts.
- Excel Power Query imports and PivotTables for price momentum, quarterly volatility, and abnormal-return analysis.
- Rolling 30-day volatility and z-score anomaly detection; the current dataset flags 323 abnormal spikes.
- Dashboard KPIs, price and quarterly-spread charts, a quarterly volatility heatmap, and a ranked spike table. The slicers control the quarterly pivot views; daily price and spike views use separate PivotTable caches.

## Project layout

- `01_raw_data/` — four benchmark source CSVs.
- `02_sql_scripts/` — SQL setup, load, views, and export scripts; run them in numeric order.
- `03_sql_exports/` — refreshed Power Query CSV sources.
- `04_excel_dashboard/` — reserved for dashboard screenshots and supporting material.
- `Energy_Volatility_Dashboard.xlsx` — final workbook in the project root.

## Dashboard preview

> Placeholder: add a screenshot of the Dashboard sheet here.
