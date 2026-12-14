-- ============================================================
-- ONLINE RETAIL DATA PLATFORM
-- FIVE REQUIRED BUSINESS ANALYSIS QUERIES
-- ============================================================


-- 1. MONTHLY REVENUE VS PREVIOUS MONTH
-- Uses LAG() to compare monthly revenue.

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS revenue_month,
        SUM(
            oi.quantity * oi.unit_price
            * (1 - COALESCE(oi.discount_pct, 0) / 100.0)
        ) AS total_revenue
    FROM staging.orders o
    JOIN staging.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY 1
)

SELECT
    revenue_month,
    total_revenue,
    LAG(total_revenue) OVER (
        ORDER BY revenue_month
    ) AS previous_month_revenue,
    total_revenue - LAG(total_revenue) OVER (
        ORDER BY revenue_month
    ) AS revenue_change
FROM monthly_revenue
ORDER BY revenue_month;


-- 2. TOP FIVE PRODUCTS BY REVENUE WITHIN EACH CATEGORY
-- Uses ROW_NUMBER() to rank products in each category.

WITH product_revenue AS (
    SELECT
        c.category_name,
        p.product_name,
        SUM(
            oi.quantity * oi.unit_price
            * (1 - COALESCE(oi.discount_pct, 0) / 100.0)
        ) AS total_revenue
    FROM staging.order_items oi
    JOIN staging.products p
        ON oi.product_id = p.product_id
    JOIN staging.categories c
        ON p.category_id = c.category_id
    GROUP BY
        c.category_name,
        p.product_name
),

ranked_products AS (
    SELECT
        category_name,
        product_name,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM product_revenue
)

SELECT *
FROM ranked_products
WHERE product_rank <= 5
ORDER BY category_name, product_rank;


-- 3. CUSTOMER LIFETIME VALUE AND CUSTOMER TIERS
-- Uses NTILE() to group customers into three tiers.

WITH customer_value AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COALESCE(
            SUM(
                oi.quantity * oi.unit_price
                * (1 - COALESCE(oi.discount_pct, 0) / 100.0)
            ),
            0
        ) AS lifetime_value
    FROM staging.customers c
    LEFT JOIN staging.orders o
        ON c.customer_id = o.customer_id
    LEFT JOIN staging.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
),

customer_tiers AS (
    SELECT
        *,
        NTILE(3) OVER (
            ORDER BY lifetime_value DESC
        ) AS tier_number
    FROM customer_value
)

SELECT
    customer_id,
    first_name,
    last_name,
    lifetime_value,
    CASE
        WHEN tier_number = 1 THEN 'Gold'
        WHEN tier_number = 2 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM customer_tiers
ORDER BY lifetime_value DESC;


-- 4. PAYMENT SUCCESS RATE BY PAYMENT METHOD

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    SUM(
        CASE
            WHEN LOWER(TRIM(payment_status)) = 'success'
            THEN 1
            ELSE 0
        END
    ) AS successful_payments,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN LOWER(TRIM(payment_status)) = 'success'
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS success_rate_percentage
FROM staging.payments
GROUP BY payment_method
ORDER BY success_rate_percentage DESC;


-- 5. NEW VS RETURNING CUSTOMERS MONTHLY

WITH customer_first_order AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date))::date
            AS first_order_month
    FROM staging.orders
    GROUP BY customer_id
),

monthly_customers AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS order_month,
        o.customer_id,
        c.first_order_month
    FROM staging.orders o
    JOIN customer_first_order c
        ON o.customer_id = c.customer_id
    GROUP BY
        DATE_TRUNC('month', o.order_date)::date,
        o.customer_id,
        c.first_order_month
)

SELECT
    order_month,
    COUNT(*) FILTER (
        WHERE order_month = first_order_month
    ) AS new_customers,
    COUNT(*) FILTER (
        WHERE order_month > first_order_month
    ) AS returning_customers
FROM monthly_customers
GROUP BY order_month
ORDER BY order_month;