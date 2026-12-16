# Shopify Sales Analysis & Power BI Dashboard

End-to-end data analytics project: a raw Shopify sales export is cleaned in
**Python (pandas)**, analyzed with **SQL (MySQL)**, and visualized in a
**Power BI** dashboard.

## Dashboard

![Shopify Sales Dashboard](dashboard/dashboard_screenshot.png)

**Key metrics**
- Total Revenue: **$4.60M** across 7,431 orders
- Average Order Value: **$618.89**
- Effective Tax Rate: **10.00%**
- Top payment gateway: Shopify Payments (58.45% of revenue)
- Top customer: $6,951.04 in total spend
- Top city by revenue: Washington ($132,299.72)

## Project workflow

1. **Data cleaning (Python / pandas)** — `python/clean_shopify_sales.py`
   - Loaded the raw 7,431-row export and checked for duplicate line items / order numbers
   - Flagged (rather than dropped) 11 rows with missing Product Id and 4 with missing Variant Id, to avoid silently losing real revenue rows
   - Re-padded 766 ZIP codes that had lost their leading zero on export
   - Standardized `CITY` from ALL CAPS to Title Case
   - Verified `Total Price Usd` = `Subtotal Price` + `Total Tax` for every row
   - Relabeled an ambiguous `"Boy's"` product-type value to a clearly named, flagged category
   - Documented constant columns (`Currency`, `Country`) instead of dropping them
   - Full log of every step: `python/cleaning_log.txt`

2. **SQL analysis (MySQL)** — `sql/shopify_analysis_queries.sql`
   - Revenue, orders, tax and AOV summary
   - Revenue by product type, gateway, city and state
   - Daily order trend
   - Top 10 customers by spend (using `Customer Id`, since several customers share a first name)
   - Data-quality flag audit

3. **Dashboard (Power BI Desktop)**
   - 5 KPI cards: Total Revenue, Total Orders, Total Tax, Tax Rate %, AOV
   - Revenue by Product Type (bar chart)
   - Revenue by Payment Gateway (donut chart)
   - Daily order volume (column chart)
   - Top 10 Customers and Top 10 Cities tables, each with a Top N filter by revenue

## Repo structure

```
├── README.md
├── python/
│   ├── clean_shopify_sales.py      # cleaning script
│   └── cleaning_log.txt            # step-by-step cleaning log
├── sql/
│   └── shopify_analysis_queries.sql
├── data/
│   └── shopify_sales_clean.csv     # cleaned dataset (7,431 rows, 23 columns)
└── dashboard/
    └── dashboard_screenshot.png
```

## Tools used

Python (pandas), MySQL, Power BI Desktop (DAX measures: `SUM`, `DISTINCTCOUNT`, `DIVIDE`).

## Author

Muhammad Usama Bin Babar
