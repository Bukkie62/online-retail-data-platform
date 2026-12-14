
CREATE SCHEMA IF NOT EXISTS analytics;

-- Customer dimension
CREATE TABLE IF NOT EXISTS analytics.dim_customer (
    customer_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT UNIQUE NOT NULL,
    full_name TEXT,
    email TEXT,
    phone TEXT,
    signup_date DATE,
    is_active BOOLEAN
);

-- Product dimension
CREATE TABLE IF NOT EXISTS analytics.dim_product (
    product_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id BIGINT UNIQUE NOT NULL,
    sku TEXT,
    product_name TEXT,
    category_name TEXT,
    unit_price NUMERIC(12, 2),
    cost_price NUMERIC(12, 2)
);

-- Date dimension
CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    day INTEGER,
    month INTEGER,
    month_name TEXT,
    quarter INTEGER,
    year INTEGER
);

-- Payment method dimension
CREATE TABLE IF NOT EXISTS analytics.dim_payment_method (
    payment_method_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_method TEXT UNIQUE NOT NULL
);

-- Order item fact table
CREATE TABLE IF NOT EXISTS analytics.fact_order_items (
    order_item_id BIGINT PRIMARY KEY,
    customer_key BIGINT REFERENCES analytics.dim_customer(customer_key),
    product_key BIGINT REFERENCES analytics.dim_product(product_key),
    date_key INTEGER REFERENCES analytics.dim_date(date_key),
    order_id BIGINT NOT NULL,
    quantity INTEGER,
    unit_price NUMERIC(12, 2),
    discount_pct NUMERIC(8, 4),
    revenue NUMERIC(14, 2)
);

-- Payment fact table
CREATE TABLE IF NOT EXISTS analytics.fact_payments (
    payment_id BIGINT PRIMARY KEY,
    customer_key BIGINT REFERENCES analytics.dim_customer(customer_key),
    date_key INTEGER REFERENCES analytics.dim_date(date_key),
    payment_method_key BIGINT REFERENCES analytics.dim_payment_method(payment_method_key),
    order_id BIGINT NOT NULL,
    amount NUMERIC(14, 2),
    payment_status TEXT
);

-- Indexes for common joins and analysis
CREATE INDEX IF NOT EXISTS idx_fact_order_items_customer
    ON analytics.fact_order_items(customer_key);

CREATE INDEX IF NOT EXISTS idx_fact_order_items_product
    ON analytics.fact_order_items(product_key);

CREATE INDEX IF NOT EXISTS idx_fact_order_items_date
    ON analytics.fact_order_items(date_key);

CREATE INDEX IF NOT EXISTS idx_fact_payments_date
    ON analytics.fact_payments(date_key);
