# IKEA Gifting – Customer Analytics & RFM Segmentation

An end-to-end customer analytics project for **IKEA Gifting**, a UK-based online gift-ware and home-decor retailer. It is a portfolio case study built on real transaction data. The goal is to find the customers who drive the most revenue, spot the ones drifting toward churn, and give the Marketing and CRM teams a clear, segment-by-segment action plan.

**Tools:** SQL Server (T-SQL) · Power BI · Excel

## Dashboard preview

### Home
![Home page](images/home.png)

### Overview
![Overview page](images/overview.png)

### RFM Analysis
![RFM analysis page](images/rfm.png)

---

## Business problem

Leadership had no structured view of which customers matter most or which ones are disengaging, so retention and marketing spend was reactive and spread evenly across all customers. This project answers five questions from the [Business Requirements Document](docs/IKEA%20Gifting%20BRD.docx):

1. Who are our most valuable customers, and how much revenue do they contribute?
2. Which customers have gone quiet and are at risk of churning?
3. How do customer value and retention trend month over month and year over year?
4. How do value and churn risk differ across countries?
5. What concrete actions should the business take for each segment?

## Dataset

[Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), UCI Machine Learning Repository: **1,067,371 transactions** from Dec 2009 to Dec 2011, covering invoices, products, quantities, unit prices, customer IDs and countries.

| File | Period | Rows |
|---|---|---|
| `data/raw/online_retail_II_2009_2010.csv` | Dec 2009 – Dec 2010 | 525,461 |
| `data/raw/online_retail_II_2010_2011.csv` | Dec 2010 – Dec 2011 | 541,910 |

A backup copy of the raw data is kept in this repo in case the source becomes unavailable, as the BRD requires.

## Workflow

```
Raw CSVs ──► SQL Server: combine, type-convert, quality-check, deduplicate ──► RetailCleaned
        ──► RFM scoring + 90-day churn flag ──► Power BI dashboard (Home · Overview · RFM)
```

### 1. Data preparation (SQL Server)

| Script | What it does |
|---|---|
| [`01_create_database.sql`](sql/01_create_database.sql) | Creates the `EccommerceCustomerAnalytics` database |
| [`02_check_row_counts.sql`](sql/02_check_row_counts.sql) | Confirms both yearly tables imported completely |
| [`03_combine_years_and_convert_types.sql`](sql/03_combine_years_and_convert_types.sql) | Unions both years into `RetailCombined`, safely converting dates (two formats via `TRY_CONVERT` + `COALESCE`) and prices |
| [`04_validate_conversion.sql`](sql/04_validate_conversion.sql) | Counts rows where date or price conversion failed |
| [`05_data_quality_checks.sql`](sql/05_data_quality_checks.sql) | Profiles missing customer IDs, zero/negative quantities (returns), missing descriptions and exact duplicates |
| [`06_deduplicate_and_create_clean_table.sql`](sql/06_deduplicate_and_create_clean_table.sql) | Removes exact duplicates with `ROW_NUMBER()` and writes `RetailCleaned` |
| [`07_export_clean_table.sql`](sql/07_export_clean_table.sql) | Exports the cleaned table for analysis |

### 2. RFM segmentation & churn

| Metric | Definition |
|---|---|
| **Recency** | Days since the customer's most recent purchase |
| **Frequency** | Number of distinct invoices in the period |
| **Monetary** | Total revenue from the customer in the period |
| **Churn** | No purchase in the trailing **90 days** |

| Segment | Profile |
|---|---|
| Champions | Recent, frequent, high spend: the most valuable customers |
| Loyal | Consistent buyers with moderate-to-high value |
| At Risk | Previously valuable, but recency has dropped |
| New | Recent first-time buyers |
| Needs Attention | Moderate recency, low frequency |
| Lost | No meaningful activity for an extended period |

### 3. Power BI dashboard

[`dashboard/IKEA Gifting Dashboard.pbix`](dashboard/) has three pages:

- **Home:** navigation page
- **Overview:** revenue, orders, customers and trends by month and country
- **RFM Analysis:** segment sizes, revenue share per segment and the churn-risk population

Open it in [Power BI Desktop](https://www.microsoft.com/power-platform/products/power-bi/desktop). The page background designs are in `dashboard/assets/`.

## Repository structure

```
├── data/raw/          Original Online Retail II CSVs (both years)
├── sql/               T-SQL cleaning pipeline, run in order 01 → 07
├── dashboard/         Power BI report (.pbix) and page background assets
├── docs/              Business Requirements Document
└── README.md
```

> **Not included:** the cleaned export (`RetailCleaned.csv`, ~107 MB) and the dashboard data workbook (`EcommerceDashboardData.xlsx`, ~67 MB). Both are too large for GitHub and can be fully rebuilt by running the SQL scripts on the raw data.

## How to reproduce

1. Import the two CSVs from `data/raw/` into SQL Server as `dbo.[Year 2009-2010]` and `dbo.[Year 2010-2011]`.
2. Run the scripts in `sql/` in order (01 → 07).
3. Open the `.pbix` in Power BI Desktop and point the data source at your cleaned table.

## Scope & assumptions

- Churn uses a fixed 90-day inactivity threshold, chosen for simplicity and interpretability rather than derived statistically.
- Wholesale and individual retail buyers are not separated, because the data doesn't distinguish them.
- Historical data only; promotions and seasonality drivers are not modelled.
- Predictive churn modelling and product-level recommendations are out of scope.
