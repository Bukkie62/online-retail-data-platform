{{ config(materialized='table') }}

SELECT DISTINCT
    LOWER(TRIM(payment_method)) AS payment_method
FROM {{ ref('stg_payments') }}
WHERE payment_method IS NOT NULL