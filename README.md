# E-Commerce Analytics Platform

An End-to-End Data Engineering and Data Analytics Project

**Building a scalable e-commerce analytics platform using Python, PostgreSQL, SQL, and Power BI.**

---

## 1. Project Overview

The E-Commerce Analytics Platform is an end-to-end data engineering and analytics project built using the Brazilian E-Commerce Public Dataset by Olist.

The project aims to transform raw e-commerce data into reliable, structured, and analytics-ready datasets through a systematic data engineering pipeline.

It combines data engineering and business analytics practices to demonstrate how raw business data can be transformed into meaningful insights for decision-making.

The platform is being developed with an industry-oriented approach, covering data ingestion, data cleaning, data validation, database management, SQL analytics, ETL automation, and business intelligence reporting.

### Project Objectives

- Build an end-to-end data engineering pipeline.
- Process multiple related e-commerce datasets.
- Perform data cleaning and quality validation.
- Design a structured PostgreSQL database.
- Develop automated ETL workflows using Python.
- Write analytical SQL queries.
- Generate business intelligence reports using Power BI.
- Extract meaningful insights about customers, sales, products, sellers, payments, and deliveries.
- Maintain a professional, reproducible, and version-controlled project.

---

## 2. Business Problems

E-commerce businesses generate large amounts of data across multiple operational areas.

However, raw data is not immediately suitable for business analysis.

This project addresses the following business questions:

1. What is the monthly sales and revenue trend?
2. Which product categories generate the highest revenue?
3. Which states and regions contribute the most sales?
4. How do customers behave, and how many customers make repeat purchases?
5. Which sellers perform best?
6. What is the distribution of customer review ratings?
7. How efficiently are orders delivered?
8. Which payment methods are most commonly used?
9. How do delivery performance and customer satisfaction relate?
10. What business opportunities can be identified from historical sales data?

---

## 3. Dataset Information

**Dataset:** Brazilian E-Commerce Public Dataset by Olist

**Source:** Kaggle

Dataset link: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains approximately 100,000 orders and multiple related CSV files covering different aspects of an e-commerce business.

### Source datasets

| Dataset | Description |
|---|---|
| Customers | Customer details and locations |
| Orders | Order information and timestamps |
| Order Items | Products purchased in each order |
| Products | Product attributes and categories |
| Sellers | Seller information |
| Payments | Payment methods and installments |
| Reviews | Customer ratings and feedback |
| Geolocation | Brazilian geographical information |
| Category Translation | Portuguese-to-English category mapping |

The original CSV files are maintained locally and are excluded from Git tracking to keep the GitHub repository lightweight.

---

## 4. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data processing and ETL development |
| Pandas | Data cleaning and transformation |
| NumPy | Numerical operations |
| PostgreSQL | Relational database |
| Neon | Cloud-hosted PostgreSQL database |
| SQL | Data analysis and business queries |
| Jupyter Notebook | Data exploration and experimentation |
| VS Code | Development environment |
| Git | Version control |
| GitHub | Source code management |
| Power BI | Interactive business intelligence dashboards |

---

## 5. Project Architecture

The platform follows a layered data architecture.

```text
                 OLIST SOURCE DATA
                        |
                        v
                 RAW DATA LAYER
                  data/raw/
                        |
                        v
               DATA PROCESSING
                 Python / Pandas
                        |
                        v
              DATA QUALITY CHECKS
             Validation and Auditing
                        |
                        v
               PROCESSED DATA LAYER
                data/processed/
                        |
                        v
               POSTGRESQL DATABASE
                   Neon Cloud
                        |
                        v
                  SQL ANALYTICS
                        |
                        v
                ANALYTICS DATA LAYER
                 data/analytics/
                        |
                        v
                  POWER BI
                Interactive Reports
                        |
                        v
               BUSINESS INSIGHTS
```

The architecture is being developed incrementally, with automation and database integration forming the next engineering stages.

---

## 6. Project Directory Structure

```text
ecommerce-analytics-platform/
│
├── data/
│   ├── raw/
│   │   └── Original Olist datasets
│   │
│   ├── processed/
│   │   └── Cleaned datasets and validation reports
│   │
│   └── analytics/
│       └── Business analytics CSV exports
│
├── docs/
│   └── Project documentation
│
├── notebooks/
│   └── 01_data_exploration.ipynb
│
├── powerbi/
│   └── Power BI reports and dashboard files
│
├── sql/
│   └── SQL scripts and analytical queries
│
├── src/
│   └── Python source code and validation scripts
│
├── .gitignore
├── README.md
└── requirements.txt
```

Note: Large datasets, credentials, virtual environments, and generated local files are excluded from GitHub where appropriate.

---

## 7. Development Progress

The project is being developed in multiple phases.

### Phase 1 — Project Setup and Data Exploration

- Project structure creation.
- Python virtual environment setup.
- Dataset inspection.
- Initial data exploration.
- Customer and dataset analysis.

### Phase 2 — Data Cleaning and Quality Validation

Completed work includes:

- Dataset inspection and validation.
- Duplicate record checks.
- Primary key validation.
- Foreign key validation.
- Missing value analysis.
- Date conversion and validation.
- Numeric data type validation.
- Payment data validation.
- Order date sequence validation.
- Product category translation handling.
- Data quality summary generation.

### Phase 3 — Analytics Data Preparation

Analytics exports prepared include:

- Monthly sales.
- Product category performance.
- Customer segments.
- Seller performance.
- Delivery by state.
- Review distribution.

### Phase 4 — Git and GitHub

- Local Git repository setup.
- Main branch configuration.
- `.gitignore` configuration.
- Dataset exclusion from Git tracking.
- Project version control.
- GitHub repository integration.

### Phase 5 — Automated ETL Pipeline

Planned development:

- Automated data ingestion.
- Python-based transformation workflows.
- Database loading.
- Incremental data processing.
- Logging and error handling.
- Pipeline execution monitoring.

### Phase 6 — PostgreSQL Database Engineering

Planned development:

- Database schema design.
- Fact and dimension tables.
- Primary and foreign key constraints.
- Data loading into Neon PostgreSQL.
- Analytical SQL queries.
- Query optimization.

### Phase 7 — Power BI Dashboard Development

Planned development:

- Data modeling.
- Relationships.
- DAX measures.
- KPI development.
- Interactive dashboards.
- Business performance analysis.

### Phase 8 — Testing and Deployment

Planned development:

- End-to-end pipeline testing.
- Data reconciliation.
- Performance evaluation.
- Documentation.
- Final GitHub project presentation.

---

## 8. Key Analytics Areas

The platform will provide insights across the following business domains.

| Business Domain | Key Metrics |
|---|---|
| Sales Analytics | Revenue, orders, monthly growth |
| Customer Analytics | Unique customers, repeat purchases |
| Product Analytics | Category revenue, item quantities |
| Seller Analytics | Seller revenue, order volume |
| Payment Analytics | Payment types, installments |
| Delivery Analytics | Delivery time, delivery performance |
| Review Analytics | Review scores, customer feedback |

---

## 9. Data Quality and Reliability

Data quality is an important part of this project.

The validation framework examines:

- Missing records and values.
- Duplicate records.
- Unique key constraints.
- Referential integrity.
- Invalid date sequences.
- Incorrect numeric data types.
- Invalid payment information.
- Product category inconsistencies.

Validation reports are generated to make data quality issues measurable and traceable.

---

## 10. Installation and Setup

### Prerequisites

Install the following:

- Python 3.12 or compatible version.
- Git.
- Visual Studio Code.
- PostgreSQL-compatible database access.
- Power BI Desktop.

### Step 1 — Clone the repository

```bash
git clone https://github.com/sumansorav123/ecommerce-analytics-platform.git
```

### Step 2 — Navigate to the project

```bash
cd ecommerce-analytics-platform
```

### Step 3 — Create a virtual environment

Windows:

```powershell
py -3.12 -m venv .venv
```

### Step 4 — Activate the environment

```powershell
.venv\Scripts\Activate.ps1
```

### Step 5 — Install dependencies

```bash
pip install -r requirements.txt
```

### Step 6 — Configure environment variables

Create a local `.env` file containing your database connection configuration.

Example:

```env
DATABASE_URL=your_postgresql_connection_string
```

Never upload real database credentials to GitHub.

### Step 7 — Add the datasets

Download the Olist dataset from Kaggle and place the original CSV files inside:

```text
data/raw/
```

The dataset files are excluded from the GitHub repository and must be obtained separately.

---

## 11. Business Intelligence Dashboard

Power BI will be used to create interactive dashboards covering:

- Executive sales overview.
- Monthly revenue trends.
- Product category performance.
- Customer segmentation.
- Seller performance.
- Delivery performance.
- Customer review analysis.

Dashboard screenshots and report files will be added here as development progresses.

---

## 12. Future Enhancements

The platform is designed to evolve beyond basic analytics.

Potential enhancements include:

- Apache Airflow for workflow orchestration.
- Apache Spark and PySpark for distributed processing.
- Cloud data storage.
- Incremental ETL and change data capture.
- Data warehouse architecture.
- Automated data quality monitoring.
- CI/CD integration.
- Advanced business forecasting.

These are future enhancements, not claims of currently implemented functionality.

---

## 13. Learning Outcomes

This project is intended to demonstrate practical skills in:

- Python programming.
- Data engineering fundamentals.
- ETL pipeline development.
- Data cleaning and transformation.
- Database design.
- PostgreSQL and SQL.
- Data quality engineering.
- Business analytics.
- Power BI reporting.
- Git and GitHub.
- End-to-end project development.

---

## 14. Project Status

**Status:** In Development

The data exploration, cleaning, validation, and analytics export preparation stages have been completed. Database integration, automated pipeline development, and final Power BI dashboards are part of the ongoing implementation.

---

## 15. Author

**Project:** E-Commerce Analytics Platform

**Developer:** Suman Sorav

**GitHub:** https://github.com/sumansorav123

---

## 16. Acknowledgements

Dataset provided by Olist through the Brazilian E-Commerce Public Dataset.

Thanks to the open-source Python, PostgreSQL, and Power BI communities for the tools and resources that support this project.

---

*This project is developed as a practical portfolio project to demonstrate end-to-end Data Engineering and Data Analytics skills.*
