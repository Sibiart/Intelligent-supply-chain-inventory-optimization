CREATE DATABASE IF NOT EXISTS supply_chain_db;
USE supply_chain_db;
SHOW TABLES;
DESCRIBE daily_sales;
-- Creating products table
CREATE TABLE IF NOT EXISTS products (
    item_id VARCHAR(20) PRIMARY KEY,
    dept_id VARCHAR(20) NOT NULL,
    cat_id VARCHAR(20) NOT NULL
);

-- Creating calendar table
CREATE TABLE IF NOT EXISTS calendar (
    date DATE PRIMARY KEY,
    d VARCHAR(10) UNIQUE,
    wm_yr_wk SMALLINT UNSIGNED,
    weekday VARCHAR(10),
    wday TINYINT UNSIGNED,
    month TINYINT UNSIGNED,
    year SMALLINT UNSIGNED,
    event_name_1 VARCHAR(50),
    event_type_1 VARCHAR(30),
    event_name_2 VARCHAR(50),
    event_type_2 VARCHAR(30),
    snap_CA TINYINT UNSIGNED,
    snap_TX TINYINT UNSIGNED,
    snap_WI TINYINT UNSIGNED
);

-- Creating daily sales table
CREATE TABLE IF NOT EXISTS daily_sales (
    item_id VARCHAR(20) NOT NULL,
    store_id VARCHAR(10) NOT NULL,
    date DATE NOT NULL,
    units_sold SMALLINT UNSIGNED NOT NULL,
    sell_price DECIMAL(10,2),
    revenue DECIMAL(12,2) NOT NULL,

    PRIMARY KEY (item_id, store_id, date),

    FOREIGN KEY (item_id)
        REFERENCES products(item_id),

    FOREIGN KEY (date)
        REFERENCES calendar(date),

    INDEX idx_date (date),
    INDEX idx_store (store_id)
);

-- Verifying inserted records
USE supply_chain_db;

SELECT COUNT(*) FROM products;

SELECT COUNT(*) FROM calendar;

SELECT * FROM products LIMIT 5;

SELECT * FROM calendar LIMIT 5;