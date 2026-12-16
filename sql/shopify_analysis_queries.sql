-- ============================================================
-- Shopify Sales Analysis — SQL Queries
-- Database: MySQL  |  Table: shopify_portfolio.shopify_sales_clean
-- Source data: shopify_sales_clean.csv (7,431 rows, cleaned in Python)
-- ============================================================

-- 1. Total revenue, orders, tax and average order value
SELECT
    ROUND(SUM(`Total Price Usd`), 2)         AS total_revenue,
    COUNT(DISTINCT `Order Number`)           AS total_orders,
    ROUND(SUM(`Total Tax`), 2)               AS total_tax,
    ROUND(SUM(`Total Tax`) / SUM(`Subtotal Price`), 4) AS tax_rate,
    ROUND(SUM(`Total Price Usd`) / COUNT(DISTINCT `Order Number`), 2) AS avg_order_value
FROM shopify_sales_clean;

-- 2. Revenue by product type (descending)
SELECT
    `Product Type`,
    ROUND(SUM(`Total Price Usd`), 2) AS revenue,
    COUNT(*)                         AS line_items
FROM shopify_sales_clean
GROUP BY `Product Type`
ORDER BY revenue DESC;

-- 3. Revenue and order count by payment gateway
SELECT
    `Gateway`,
    ROUND(SUM(`Total Price Usd`), 2)              AS revenue,
    COUNT(DISTINCT `Order Number`)                AS orders,
    ROUND(100.0 * SUM(`Total Price Usd`) /
        (SELECT SUM(`Total Price Usd`) FROM shopify_sales_clean), 2) AS pct_of_revenue
FROM shopify_sales_clean
GROUP BY `Gateway`
ORDER BY revenue DESC;

-- 4. Daily order volume (trend over the 7-day window in the dataset)
SELECT
    DATE(`Invoice Date`)             AS order_date,
    COUNT(DISTINCT `Order Number`)   AS orders,
    ROUND(SUM(`Total Price Usd`), 2) AS revenue
FROM shopify_sales_clean
GROUP BY DATE(`Invoice Date`)
ORDER BY order_date;

-- 5. Top 10 customers by total spend (unique customer, not by name —
--    several customers share a first name, so Customer Id is used)
SELECT
    `Customer Id`,
    `Billing Address First Name`,
    `Billing Address Last Name`,
    ROUND(SUM(`Total Price Usd`), 2) AS total_spent,
    COUNT(DISTINCT `Order Number`)   AS orders
FROM shopify_sales_clean
GROUP BY `Customer Id`, `Billing Address First Name`, `Billing Address Last Name`
ORDER BY total_spent DESC
LIMIT 10;

-- 6. Top 10 cities by revenue
SELECT
    `CITY`,
    ROUND(SUM(`Total Price Usd`), 2) AS revenue,
    COUNT(DISTINCT `Order Number`)   AS orders
FROM shopify_sales_clean
GROUP BY `CITY`
ORDER BY revenue DESC
LIMIT 10;

-- 7. Data-quality flags raised during cleaning (kept, not dropped)
SELECT
    SUM(flag_missing_product_id)      AS missing_product_id,
    SUM(flag_missing_variant_id)      AS missing_variant_id,
    SUM(flag_total_mismatch)          AS total_price_mismatch,
    SUM(flag_product_type_relabeled)  AS relabeled_product_type
FROM shopify_sales_clean;

-- 8. Revenue by state/province (geographic breakdown)
SELECT
    `Billing Address Province`,
    ROUND(SUM(`Total Price Usd`), 2) AS revenue,
    COUNT(DISTINCT `Order Number`)   AS orders
FROM shopify_sales_clean
GROUP BY `Billing Address Province`
ORDER BY revenue DESC;
