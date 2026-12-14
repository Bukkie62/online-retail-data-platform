
-- Online Retail Data Platform
-- Warehouse staging table definitions
-- All tables are created in the local warehouse.

CREATE SCHEMA IF NOT EXISTS staging;

-- 1. Categories
CREATE TABLE IF NOT EXISTS staging.categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT UNIQUE,
    description TEXT,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- 2. Customers
CREATE TABLE IF NOT EXISTS staging.customers (
    customer_id BIGINT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    email TEXT,
    phone TEXT,
    signup_date DATE,
    is_active BOOLEAN,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- 3. Addresses
CREATE TABLE IF NOT EXISTS staging.addresses (
    address_id BIGINT PRIMARY KEY,
    customer_id BIGINT,
    address_type TEXT,
    address_line TEXT,
    city TEXT,
    state TEXT,
    country TEXT,
    postal_code TEXT,
    is_default BOOLEAN,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- 4. Products
CREATE TABLE IF NOT EXISTS staging.products (
    product_id BIGINT PRIMARY KEY,
    category_id INTEGER,
    sku TEXT UNIQUE,
    product_name TEXT,
    unit_price NUMERIC,
    cost_price NUMERIC,
    is_active BOOLEAN,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- 5. Orders
CREATE TABLE IF NOT EXISTS staging.orders (
    order_id BIGINT PRIMARY KEY,
    customer_id BIGINT,
    shipping_address_id BIGINT,
    order_date TIMESTAMPTZ,
    status TEXT,
    total_amount NUMERIC,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- 6. Order items
CREATE TABLE IF NOT EXISTS staging.order_items (
    order_item_id BIGINT PRIMARY KEY,
    order_id BIGINT,
    product_id BIGINT,
    quantity INTEGER,
    unit_price NUMERIC,
    discount_pct NUMERIC,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- 7. Payments
CREATE TABLE IF NOT EXISTS staging.payments (
    payment_id BIGINT PRIMARY KEY,
    order_id BIGINT,
    payment_method TEXT,
    payment_status TEXT,
    amount NUMERIC,
    transaction_ref TEXT,
    paid_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);
