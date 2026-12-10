CREATE DATABASE IF NOT EXISTS energy_tracker;
USE energy_tracker;

-- 1. Dimension Tables
CREATE TABLE dim_commodities (
    commodity_id INT PRIMARY KEY,
    commodity_name VARCHAR(50) NOT NULL,
    category VARCHAR(30),
    unit VARCHAR(20)
);

CREATE TABLE dim_regions (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL,
    benchmark_hub VARCHAR(50)
);

CREATE TABLE dim_contracts (
    contract_id INT PRIMARY KEY,
    commodity_id INT,
    region_id INT,
    contract_code VARCHAR(20) NOT NULL,
    delivery_term VARCHAR(20),
    FOREIGN KEY (commodity_id) REFERENCES dim_commodities(commodity_id),
    FOREIGN KEY (region_id) REFERENCES dim_regions(region_id)
);

-- 2. Main Fact Table (Cleaned Data Goes Here)
CREATE TABLE fact_spot_prices (
    price_id INT AUTO_INCREMENT PRIMARY KEY,
    contract_id INT,
    trade_date DATE NOT NULL,
    close_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (contract_id) REFERENCES dim_contracts(contract_id)
);

-- 3. Populate Master / Dimension Data
INSERT INTO dim_commodities VALUES
(1, 'WTI Crude Oil', 'Oil', 'USD/bbl'),
(2, 'Brent Crude Oil', 'Oil', 'USD/bbl'),
(3, 'Henry Hub Natural Gas', 'Gas', 'USD/MMBtu'),
(4, 'US Gulf Coast Gasoline', 'Refined', 'USD/gal');

INSERT INTO dim_regions VALUES
(1, 'North America', 'Cushing, OK'),
(2, 'Europe', 'ICE London'),
(3, 'North America', 'Erath, LA'),
(4, 'North America', 'US Gulf Coast');

INSERT INTO dim_contracts VALUES
(101, 1, 1, 'WTI-SPOT', 'Spot'),
(102, 2, 2, 'BRN-SPOT', 'Spot'),
(103, 3, 3, 'NG-HH-SPOT', 'Spot'),
(104, 4, 4, 'GAS-GULF-SPOT', 'Spot');