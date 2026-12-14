
# Online Retail Data Warehouse — ERD

## 1. Fact table grain

The grain of `fact_order_items` is one row per product line within an order.

Each row represents a product, its quantity, unit price, discount, and calculated revenue for a particular order.

## 2. Warehouse design

The warehouse uses a star schema with two fact tables and four dimensions.

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : places
    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : contains
    DIM_DATE ||--o{ FACT_ORDER_ITEMS : dates
    DIM_CUSTOMER ||--o{ FACT_PAYMENTS : makes
    DIM_DATE ||--o{ FACT_PAYMENTS : dates
    DIM_PAYMENT_METHOD ||--o{ FACT_PAYMENTS : uses

    DIM_CUSTOMER {
        int customer_key PK
        bigint customer_id
        text full_name
        text email
        text phone
        date signup_date
        boolean is_active
    }

    DIM_PRODUCT {
        int product_key PK
        bigint product_id
        text sku
        text product_name
        text category_name
        numeric unit_price
        numeric cost_price
    }

    DIM_DATE {
        int date_key PK
        date full_date
        int day
        int month
        text month_name
        int quarter
        int year
    }

    DIM_PAYMENT_METHOD {
        int payment_method_key PK
        text payment_method
    }

    FACT_ORDER_ITEMS {
        bigint order_item_id PK
        int customer_key FK
        int product_key FK
        int date_key FK
        bigint order_id
        int quantity
        numeric unit_price
        numeric discount_pct
        numeric revenue
    }

    FACT_PAYMENTS {
        bigint payment_id PK
        int customer_key FK
        int date_key FK
        int payment_method_key FK
        bigint order_id
        numeric amount
        text payment_status
    }
```

## 3. Design decisions

- Surrogate keys are used for dimension tables.
- Original source IDs are retained for traceability.
- `fact_order_items` supports product revenue and customer lifetime value analysis.
- `fact_payments` supports payment success rate analysis.
- `dim_date` supports monthly and yearly reporting.
- `dim_payment_method` supports payment-method comparisons.

## 4. Warehouse layers

- `staging`: raw copies of the seven source tables.
- `analytics`: cleaned dimensions and fact tables created using dbt.
