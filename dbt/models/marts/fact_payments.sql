{{ config(materialized='table') }}

SELECT
    pay.payment_id,
    o.customer_id,
    TO_CHAR(pay.paid_at::date, 'YYYYMMDD')::INTEGER AS date_key,
    LOWER(TRIM(pay.payment_method)) AS payment_method,
    pay.order_id,
    pay.amount,
    LOWER(TRIM(pay.payment_status)) AS payment_status
FROM {{ ref('stg_payments') }} pay
INNER JOIN {{ ref('stg_orders') }} o
    ON pay.order_id = o.order_id