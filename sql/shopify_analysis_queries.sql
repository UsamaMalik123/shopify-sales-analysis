select count(*) from shopify_sales_clean;
DESCRIBE shopify_sales_clean;

SELECT `Billing Address Zip` FROM shopify_sales_clean 
WHERE LENGTH(`Billing Address Zip`) < 5 
LIMIT 5;

SELECT COUNT(*) FROM shopify_sales_clean
 WHERE `Product Id` IS NULL OR `Product Id` = '';
 select * from shopify_sales_clean;
 
 select `Product Type`, count(*) as num_orders, sum(`Total Price Usd`) as Revenue from shopify_sales_clean
 group by `Product Type`
 order by `Revenue` desc;
 
 select * from shopify_sales_clean;
select DATE(`Invoice Date`), count(*) as num_orders, sum(`Total Price Usd`) as daily_revenue
from shopify_sales_clean
group by DATE(`Invoice Date`)
order by DATE(`Invoice Date`);

select `Gateway` , count(*) as num_orders, sum(`Total Price Usd`) as daily_revenue
from shopify_sales_clean
group by `Gateway`
order by num_orders desc;
 
 select DATE(`Invoice Date`) as order_day, 
       count(*) as num_orders, 
       sum(`Total Price Usd`) as daily_revenue,
       sum(`Total Price Usd`) / count(*) as avg_order_value
from shopify_sales_clean
group by DATE(`Invoice Date`)
order by order_day;


Select `Customer id`,`Billing Address First Name` ,count(*) as Total_Orders ,sum(`Total Price Usd`) as Total_Spend
from shopify_sales_clean
group by `Customer id`,`Billing Address First Name`
order by Total_Spend desc
limit 10;

select `Billing Address Province` , count(*) as num_orders, sum(`Total Price Usd`) as daily_revenue
from shopify_sales_clean
group by `Billing Address Province`
order by num_orders desc;
 
select 
    sum(`Total Tax`) as total_tax,
    sum(`Subtotal Price`) as total_subtotal,
    sum(`Total Tax`) / sum(`Subtotal Price`) * 100 as tax_rate_percent
from shopify_sales_clean;


select
    sum(case when flag_customer_id_zero = 'True' 
          or flag_missing_product_id = 'True' 
          or flag_unclear_product_type = 'True' 
          or flag_missing_variant_id = 'True' 
          then 1 else 0 end) as flagged_rows,
    count(*) as total_rows,
    sum(case when flag_customer_id_zero = 'True' 
          or flag_missing_product_id = 'True' 
          or flag_unclear_product_type = 'True' 
          or flag_missing_variant_id = 'True' 
          then `Total Price Usd` else 0 end) as flagged_revenue,
    sum(`Total Price Usd`) as total_revenue
from shopify_sales_clean;

select 
    26 / 7431 * 100 as pct_rows_flagged,
    15120.05 / 4598960.87 * 100 as pct_revenue_flagged;
    
    
    
    
    -- ============================================================
-- SHOPIFY SALES DATA ANALYSIS — SUMMARY
-- Dataset: 7,431 orders, 18–24 Mar 2025
-- ============================================================
--
-- DATA CLEANING (done in Python/pandas):
-- - Fixed 766 ZIP codes that lost leading zeros on load
-- - Converted CITY from ALL CAPS to Title Case
-- - Relabeled 13 rows with ambiguous "Boy's" Product Type
-- - Flagged (not dropped) 4 categories of anomalies:
--     2 rows with Customer Id = 0
--     11 rows with missing Product Id
--     13 rows with unclear Product Type
--     4 rows with missing Variant Id
-- - Verified 0 duplicate rows, 0 Total Price mismatches
--
-- MYSQL IMPORT:
-- - First import attempt silently dropped 11 rows (caused by
--   blank values in numeric-typed columns). Diagnosed by
--   comparing Order Numbers between source CSV and MySQL table.
-- - Fixed by re-importing with Billing Address Zip, Product Id,
--   and Variant Id explicitly set to TEXT type.
-- - Final row count verified to match source: 7,431 rows exactly.
--
-- KEY FINDINGS:
-- 1. Revenue by Product Type: Running Shoes is the top category
--    (2,618 orders, ~$1,616,946 revenue), well ahead of Tennis
--    Shoes (~$971,943) and Walking Shoes (~$688,161).
-- 2. Daily trend: Orders ranged from 945/day (18th, 23rd) to
--    1,204/day (24th). Revenue tracked order volume closely.
-- 3. Payment Gateway: Shopify Payments handles 58% of orders
--    and revenue (4,296 orders, ~$2.69M); PayPal and Gift Card
--    are next, each around 1,275–1,300 orders.
-- 4. Average Order Value: Highly stable, $611–$625 across every
--    single day — daily revenue swings are driven by order
--    volume, not basket size.
-- 5. Top spenders: #1 is a single $6,951.04 order (the dataset's
--    max order value), not a repeat-purchase pattern. Genuine
--    repeat customers (e.g. 7 orders / ~$4,272 total) are a
--    distinct, more meaningful loyalty signal.
-- 6. Geography: California, Texas, Florida, New York and Ohio
--    are the top 5 states by revenue. Washington, Houston, and
--    New York City are the top 3 cities.
-- 7. Tax rate: A flat, consistent 10.00% is applied across all
--    orders — a clean, expected result.
-- 8. Data quality impact: Only 26 of 7,431 rows (0.35%) and
--    $15,120 of $4,598,961 revenue (0.33%) are affected by any
--    flagged anomaly. Findings above are not meaningfully
--    distorted by these known issues.
-- ============================================================