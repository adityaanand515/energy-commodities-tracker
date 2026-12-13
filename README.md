# Commodities & Energy Volatility Tracker

A reproducible MySQL and Microsoft Excel project for exploring energy benchmark prices, price momentum, quarterly spreads, and return anomalies. The analysis covers 2021–2026 FRED observations for four benchmarks.

[Open the Excel dashboard](./Energy_Volatility_Dashboard.xlsx)

## Benchmarks and data

| Benchmark | FRED series | Unit |
| --- | --- | --- |
| Brent Crude Oil | `DCOILBRENTEU` | USD/barrel |
| WTI Crude Oil | `DCOILWTICO` | USD/barrel |
| Henry Hub Natural Gas | `DHHNGSP` | USD/MMBtu |
| US Gulf Coast Gasoline | `DGASUSGULF` | USD/gallon |

The source CSVs contain observations beginning in 2010. The SQL views and exports used by the dashboard are filtered to `trade_year >= 2021`.

## What the project does

- Cleans and loads benchmark prices into a MySQL fact table with commodity, region, and contract dimensions.
- Calculates daily returns, 7-day and 30-day moving averages, week-over-week and month-over-month changes, and 30-day return volatility.
- Calculates a rolling z-score for daily returns and flags an `Abnormal Spike` when `ABS(z_score) >= 2.0`.
- Summarizes each commodity quarter with average close, average 30-day moving average, price spread (`MAX(close_price) - MIN(close_price)`), and high-volatility-day count. A high-volatility day is a daily return with absolute value of at least 4%.
- Loads the exported views into Excel Power Query and displays KPI cards, PivotCharts, a quarterly heatmap, and the Top 10 spike table.

### Current data snapshot

The workbook currently shows **323 abnormal spikes**. The project exports contain 5,949 rows each for price momentum and volatility anomalies, plus 96 quarterly summary rows. These are snapshot counts and will change if the source data changes.

## Dashboard

The workbook uses native Excel Power Query, PivotTables, PivotCharts, and slicers; it contains no VBA macros. The Dashboard includes:

- Average close price, abnormal-spike count, and maximum quarterly price spread KPIs.
- A daily close-price and moving-average line chart.
- A quarterly price-spread bar chart.
- A green-to-yellow-to-red heatmap of high-volatility days by quarter and commodity.
- The 10 highest absolute z-scores among abnormal-spike records.
- Commodity and trade-year slicers.

**Slicer scope:** the commodity and trade-year slicers filter the quarterly heatmap. The daily momentum chart and spike table use separate PivotTable caches and do not respond to those slicers.

## Repository layout

```text
01_raw_data/       FRED source CSVs for the four benchmarks
02_sql_scripts/    Schema, load, analytical-view, and export SQL scripts
03_sql_exports/    Checked-in price-momentum and volatility-anomaly CSV sources
04_excel_dashboard/ Reserved for dashboard support files (currently contains .gitkeep)
Energy_Volatility_Dashboard.xlsx
README.md
```

## Requirements

- MySQL 8.0 or newer (the views use common table expressions and window functions).
- MySQL Workbench or another way to create/import CSV staging tables and run SQL scripts.
- Microsoft Excel desktop on Windows for Power Query, PivotTables, PivotCharts, and slicers.

## Set up the database

1. Create a MySQL connection and run `02_sql_scripts/01_schema_setup.sql` once. It creates the `energy_tracker` database, dimensions, and fact table.
2. Create and import the four raw CSVs into staging tables. The load script expects the following table and column names:

   | Staging table | CSV | Data columns |
   | --- | --- | --- |
   | `stg_wti` | `wti_crude.csv` | `observation_date`, `DCOILWTICO` |
   | `stg_brent` | `brent_crude.csv` | `observation_date`, `DCOILBRENTEU` |
   | `stg_gas` | `henry_hub_gas.csv` | `observation_date`, `DHHNGSP` |
   | `stg_gasoline` | `gulf_gasoline.csv` | `observation_date`, `DGASUSGULF` |

   Import the value columns as text or compatible numeric columns so blank and `.` observations can be filtered by the load script. The source CSVs use `observation_date` in `YYYY-MM-DD` form.
3. Run `02_sql_scripts/02_data_cleaning_load.sql` to rebuild `fact_spot_prices` from those staging tables. **This script truncates the fact table before loading it.**
4. Run `02_sql_scripts/03_analytical_views.sql` to create or replace the analytical views.
5. Run `02_sql_scripts/04_export_views.sql` to export the three views. The script writes server-side files to `C:/ProgramData/MySQL/MySQL Server 9.7/Uploads/`. Adjust that path to a directory allowed by the server's `secure_file_priv` setting; the MySQL account also needs permission to write server-side exports. MySQL `INTO OUTFILE` will not overwrite an existing file, so move or remove old exports before rerunning.
6. Copy `export_price_momentum.csv` and `export_volatility_anomalies.csv` into `03_sql_exports/`. The SQL export script also creates `export_quarterly_summary.csv`; it is not currently included in that folder. If the quarterly query should refresh from a project-local CSV, copy that file there and update the query source.

## Refresh the Excel dashboard

1. Open `Energy_Volatility_Dashboard.xlsx` in Microsoft Excel desktop.
2. Choose **Data → Refresh All** and wait for the three Power Query tables and PivotTables to finish refreshing.
3. Open `Dashboard` to review the updated KPIs, charts, heatmap, and spike ranking. Clear any slicer selections to restore the full heatmap view.

The SQL export path is server-side. The checked-in price-momentum and anomaly CSVs live in `03_sql_exports/`; the workbook queries for these feeds use that folder. Check each query's source path before refreshing. The quarterly summary CSV is generated by the export script but is not currently checked into `03_sql_exports/`.

## SQL scripts

1. `01_schema_setup.sql` — database, dimension tables, fact table, and benchmark reference rows.
2. `02_data_cleaning_load.sql` — loads valid observations from the staging tables into the fact table.
3. `03_analytical_views.sql` — price momentum, volatility anomaly, and quarterly summary views plus a verification query.
4. `04_export_views.sql` — CSV exports for the three views.

## Dashboard preview

A screenshot is not included in the repository yet. Open the linked workbook and select the `Dashboard` sheet to view the current dashboard.
