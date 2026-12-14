{{ config(materialized='table') }}

SELECT
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    p.unit_price,
    p.cost_price,
    p.is_active
FROM {{ ref('stg_products') }} p
LEFT JOIN {{ ref('stg_categories') }} c
    ON p.category_id = c.category_id