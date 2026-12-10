# E-commerce Analytics Platform

## Data Dictionary

### Project Overview

This project analyzes the Olist Brazilian E-Commerce Public Dataset to understand customer behavior, sales performance, payment trends, product performance, and delivery operations.

### Dataset Information

| Dataset | Description |
|---|---|
| Customers | Customer identification and location information |
| Orders | Order status and purchase/delivery dates |
| Order Items | Products, sellers, prices and freight |
| Order Payments | Payment methods and payment values |
| Order Reviews | Customer ratings and feedback |
| Products | Product attributes and categories |
| Sellers | Seller identification and location |
| Geolocation | Brazilian ZIP code geographic information |
| Category Translation | Portuguese-to-English product category mapping |

### Data Source

Olist Brazilian E-Commerce Public Dataset.

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

### Documentation Status

Initial documentation created. Column-level definitions, data types, primary keys, foreign keys and relationships will be added after dataset exploration.

### Project Technology Stack

- Python
- Pandas
- NumPy
- PostgreSQL
- SQL
- Power BI
- PySpark
- Apache Airflow

## Data Quality Report

### 1. Dataset Overview

- Total datasets inspected: 9
- Total records across datasets: 1,650,462
- Datasets containing missing values: 3
- Datasets without missing values: 6

### 2. Missing Values Summary

| Dataset | Missing Values |
|---|---:|
| Customers | 0 |
| Geolocation | 0 |
| Orders | 4,908 |
| Order Items | 0 |
| Order Payments | 0 |
| Order Reviews | 145,903 |
| Products | 2,448 |
| Sellers | 0 |
| Category Translation | 0 |
| **Total** | **153,259** |

### 3. Orders Dataset Findings

Missing values were identified in:

- `order_approved_at`: 160
- `order_delivered_carrier_date`: 1,783
- `order_delivered_customer_date`: 2,965

Order status analysis identified:

- 8 delivered orders with missing customer delivery dates.
- 14 delivered orders with missing approval timestamps.
- Shipped, canceled, unavailable, invoiced and processing orders also contain missing delivery dates.

**Planned treatment:** Investigate unusual records and preserve legitimate missing timestamps. Do not generate artificial dates.

### 4. Order Reviews Dataset Findings

- `review_comment_title`: 87,656 missing values.
- `review_comment_message`: 58,247 missing values.

**Planned treatment:** Preserve reviews without written comments. Missing text does not mean the review is invalid.

### 5. Products Dataset Findings

- 610 products have missing category and descriptive information.
- 2 products have missing physical dimension and weight information.

**Planned treatment:** Investigate missing product attributes. Do not assume unknown values are zero.

### 6. Data Quality Decisions

1. Do not delete records simply because some fields are missing.
2. Preserve original raw CSV files.
3. Investigate unusual records before transformation.
4. Use appropriate NULL handling in PostgreSQL.
5. Document every cleaning and transformation decision.

### 7. Current Project Status

- [x] Dataset inventory
- [x] Dataset structure inspection
- [x] Primary key validation
- [x] Foreign key validation
- [x] Missing-value analysis
- [x] Order status analysis
- [x] Initial data-quality investigation
- [x] Data cleaning
- [ ] Data transformation

### 8. Missing Product Category Business Impact

- Products with missing categories: 610
- Related order item records: 1,603
- Total item revenue: R$179,535.28

**Decision:**

Products with missing category information will not be deleted because they have contributed to actual sales.

Missing categories will remain NULL in the cleaned dataset. A reporting label such as "Unknown" can be introduced later in the analytics layer.

Physical measurements that are unavailable will also remain NULL.

### Review Dataset Quality Investigation

- Total review records: 99,224
- Missing review IDs: 0
- Repeated review IDs: 789
- Additional records associated with repeated IDs: 814
- Exact duplicate rows: 0
- Missing review scores: 0
- Invalid review scores: 0
- Review orders missing from orders dataset: 0

Investigation:
Repeated review IDs have consistent review scores,
comments, creation dates, and answer timestamps.
However, they are associated with multiple orders.

Decision:
Preserve all review records. Do not delete repeated
review IDs without further investigation.

### Review Date Quality and Response Time

- Total review records: 99,224
- Invalid date sequences: 0
- Missing review dates: 0
- Average response time: 3.15 days
- Median response time: 1.67 days
- Maximum response time: 518.70 days

Investigation:
Some reviews have unusually long response times,
including records exceeding one year.

Decision:
Preserve all records and original timestamps.
Do not remove long response times automatically.
Keep review_response_days for business analysis.



# Phase 2 — Data Cleaning and Preparation

## Verification Results

- Total verification checks: 76
- Passed: 74
- Review required: 2
- Failed: 0

## Data Cleaning Completed

- Loaded and prepared all nine Olist datasets.
- Converted date columns to datetime.
- Validated primary keys and foreign key relationships.
- Checked numeric data types and payment values.
- Removed 261,831 exact duplicate geolocation rows.
- Preserved multiple geographical coordinates per ZIP prefix.
- Created review_response_days.
- Created product_category_name_reporting.
- Created order date-quality flags.
- Saved all nine processed datasets.

## Data Quality Decisions

1. Original raw CSV files remain unchanged.
2. Two invalid payment installment values were changed to missing.
   Original values were preserved in payment_installments_raw.
3. Missing product categories are represented as Unknown in the reporting column.
4. Review response times are retained, including unusually long durations.
5. Exact duplicate geolocation rows were removed from processed data.
6. Order date anomalies were retained and flagged.

## Outstanding Data Quality Reviews

| Issue | Records | Treatment |
|---|---:|---|
| Carrier before approval | 1,359 | Preserved and flagged |
| Delivery before carrier | 23 | Preserved and flagged |

## Output Files

- Nine processed CSV datasets
- phase_2_data_quality_summary.csv
- phase_2_verification_report.csv
- phase_2_status_summary.csv

## Phase 2 Status

Data cleaning, preparation, saving, and final verification completed.

Verification result: 74 PASS, 2 REVIEW, 0 FAIL.
