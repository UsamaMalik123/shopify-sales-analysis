# Shopify Sales Analysis & Power BI Dashboard

End-to-end data analytics project: a raw Shopify sales export is cleaned in
**Python (pandas, Jupyter)**, analyzed with **SQL (MySQL)**, and visualized in a
**Power BI** dashboard.

## Dashboard

![Shopify Sales Dashboard](dashboard/dashboard_screenshot.png)

**Key metrics**
- Total Revenue: **$4.60M** across 7,431 orders (18–24 Mar 2025)
- Average Order Value: **$618.89** — stable at $611–$625 every single day
- Effective Tax Rate: a flat **10.00%** across all orders
- Top payment gateway: Shopify Payments (58% of orders/revenue, ~$2.69M)
- Top customer: a single $6,951.04 order (the dataset's max order value)
- Top city by revenue: Washington ($132,299.72)

## Project workflow

1. **Data cleaning (Python / pandas)** — `notebook/Shopify.ipynb`, `python/clean_shopify_sales.py`
   - Loaded the raw 7,431-row export and checked for duplicate line items / order numbers (0 found)
   - Fixed 766 ZIP codes that had lost their leading zero on export
   - Standardized `CITY` from ALL CAPS to Title Case
   - Relabeled 13 rows with an ambiguous `"Boy's"` Product Type
   - Flagged (not dropped) 4 categories of anomalies rather than silently discarding rows: 2 rows with `Customer Id = 0`, 11 with missing Product Id, 13 with unclear Product Type, 4 with missing Variant Id
   - Verified `Total Price Usd` = `Subtotal Price` + `Total Tax` for every row (0 mismatches)
   - Full log of every step: `python/cleaning_log.txt`

2. **MySQL import** — re-imported with `Billing Address Zip`, `Product Id` and `Variant Id` explicitly set to `TEXT`, after a first attempt silently dropped 11 rows due to blank values in numeric-typed columns. Final row count verified against the source CSV: 7,431 rows exactly.

3. **SQL analysis (MySQL)** — `sql/shopify_analysis_queries.sql`
   - Revenue, orders, tax and AOV summary
   - Revenue by product type, gateway, city and state
   - Daily order trend and average order value per day
   - Top 10 customers by spend (using `Customer Id`, since several customers share a first name)
   - Data-quality flag audit (only 0.35% of rows / 0.33% of revenue affected)

4. **Dashboard (Power BI Desktop)** — `powerbi/shopify.pbix`
   - 5 KPI cards: Total Revenue, Total Orders, Total Tax, Tax Rate %, AOV
   - Revenue by Product Type (bar chart) — Running Shoes is the top category (~$1.62M)
   - Revenue by Payment Gateway (donut chart)
   - Daily order volume (column chart)
   - Top 10 Customers and Top 10 Cities tables, each with a Top N filter by revenue

## Key findings

1. **Revenue by Product Type**: Running Shoes leads (2,618 orders, ~$1,616,946), ahead of Tennis Shoes (~$971,943) and Walking Shoes (~$688,161).
2. **Daily trend**: Orders ranged from 945/day to 1,204/day; revenue tracked order volume closely, not basket size.
3. **Payment Gateway**: Shopify Payments handles 58% of orders and revenue; PayPal and Gift Card follow, each ~1,275–1,300 orders.
4. **AOV**: Highly stable, $611–$625 across every day in the dataset.
5. **Top spenders**: the #1 spot is a single large order, not a repeat-purchase pattern — genuine repeat customers (e.g. 7 orders / ~$4,272 total) are a more meaningful loyalty signal.
6. **Geography**: California, Texas, Florida, New York and Ohio are the top 5 states; Washington, Houston and New York City are the top 3 cities.
7. **Tax rate**: a clean, consistent 10.00% across all orders.
8. **Data quality impact**: only 26 of 7,431 rows (0.35%) and $15,120 of $4,598,961 revenue (0.33%) are touched by any flagged anomaly — findings are not meaningfully distorted by these known issues.

## Repo structure

```
├── README.md
├── notebook/
│   └── Shopify.ipynb               # exploratory cleaning & analysis in Jupyter
├── python/
│   ├── clean_shopify_sales.py      # cleaning script
│   └── cleaning_log.txt            # step-by-step cleaning log
├── sql/
│   └── shopify_analysis_queries.sql
├── data/
│   ├── shopify_sales_clean.csv     # cleaned dataset (7,431 rows)
│   └── shopify_sales_clean.xlsx
├── powerbi/
│   └── shopify.pbix                # Power BI Desktop file
└── dashboard/
    └── dashboard_screenshot.png
```

## Tools used

Python (pandas, Jupyter), MySQL, Power BI Desktop (DAX measures: `SUM`, `DISTINCTCOUNT`, `DIVIDE`).

## Author

Muhammad Usama Bin Babar
