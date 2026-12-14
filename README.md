# Online Retail Data Platform

## Project Overview

This project develops an online retail data platform using PostgreSQL, Python, and dbt. It is designed to extract retail data, load it into staging tables, transform it into an analytics-ready data warehouse, and support business reporting.

## Architecture

The intended workflow is:

Source PostgreSQL Database → Python Extraction → Staging Tables → dbt Transformations → Analytics Data Warehouse → SQL Analysis

## Technologies

- PostgreSQL
- Python
- SQL
- dbt Core
- pandas
- SQLAlchemy
- Git

## Project Structure

```text
retail-data-platform/
├── data/
│   ├── raw/
│   └── processed/
├── dbt/
│   ├── models/
│   │   ├── staging/
│   │   └── marts/
│   └── seeds/
├── docs/
├── logs/
├── sql/
│   ├── analysis/
│   ├── warehouse_ddl.sql
│   └── analytics_ddl.sql
├── src/
│   ├── config/
│   ├── extraction/
│   ├── loading/
│   └── utils/
├── tests/
├── .env.example
└── requirements.txt
```

## Database Design

The warehouse includes customer, product, date, and payment method dimensions, alongside order-item and payment fact tables.

The staging layer contains seven source-aligned tables:

- categories
- customers
- addresses
- products
- orders
- order_items
- payments

## dbt Models and Testing

The dbt project contains:

- 7 staging models
- 5 analytics models
- 18 configured data quality tests

The models and tests were successfully executed against the local warehouse. However, the staging tables currently contain no source records.

## SQL Analysis

The SQL analysis file covers:

1. Monthly revenue and previous-month comparison.
2. Top five products by category.
3. Customer lifetime value and customer segmentation.
4. Payment success rate by payment method.
5. New versus returning customers.

## Setup

Install the Python dependencies:

```bash
pip install -r requirements.txt
```

Configure the required database connection variables in a local `.env` file. Do not commit credentials.

Run dbt commands from the `dbt/` directory:

```bash
dbt debug
dbt parse
dbt run
dbt test
dbt docs generate
```

## Current Limitations

The instructor-provided source database credentials and records were not available; only the project guide was provided. Therefore, live extraction and loading from the actual source database could not be verified.

The staging tables are empty, so successful dbt model execution and test execution do not demonstrate validation against real retail records.

The project requires source database access to complete and verify the full ingestion workflow.

## Security

Database credentials should be stored in `.env`, which must remain excluded from version control. Use `.env.example` as the configuration template.