# Data Quality Report

## 1. Purpose

This document describes the data quality checks configured for the Online Retail Data Platform.

## 2. Source Data Availability

The project guide identifies a read-only PostgreSQL source database containing seven tables in the `shop` schema.

However, instructor-provided source database credentials and access were not available. Only the project guide was provided.

As a result, extraction from the actual source database could not be completed.

## 3. Staging Tables

Seven staging tables were created:

- categories
- customers
- addresses
- products
- orders
- order_items
- payments

These tables are currently empty because source data was unavailable.

## 4. Configured Data Quality Tests

The dbt project contains 18 configured data quality tests covering:

- Not-null checks
- Uniqueness checks
- Relationship checks between related tables

All 18 configured tests executed successfully.

Important: The tests ran against empty staging relations. Their successful execution confirms that the tests are configured and executable, but does not establish the quality of actual retail records.

## 5. Limitations

The following checks require actual source records and could not be validated:

- Missing values in source records
- Duplicate source records
- Invalid payment statuses
- Invalid order or product references
- Actual revenue and payment accuracy

## 6. Conclusion

The database structures, dbt models, and configured tests have been created. Full data quality validation remains dependent on receiving access to the instructor-provided source database and its records.