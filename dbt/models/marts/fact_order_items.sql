{{ config(materialized='table') }}

SELECT
    oi.order_item_id,
    c.customer_id,
    p.product_id,
    TO_CHAR(o.order_date::date, 'YYYYMMDD')::INTEGER AS date_key,
    oi.order_id,
    oi.quantity,
    oi.unit_price,
    COALESCE(oi.discount_pct, 0) AS discount_pct,
    (
        oi.quantity * oi.unit_price
        * (1 - COALESCE(oi.discount_pct, 0) / 100.0)
    ) AS revenue
FROM {{ ref('stg_order_items') }} oi
INNER JOIN {{ ref('stg_orders') }} o
    ON oi.order_id = o.order_id
INNER JOIN {{ ref('stg_customers') }} c
    ON o.customer_id = c.customer_id
INNER JOIN {{ ref('stg_products') }} p
    ON oi.product_id = p.product_id