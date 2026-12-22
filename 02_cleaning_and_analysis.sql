USE sales_analysis;

-- 2. Inspect raw data
SELECT * FROM sales_raw LIMIT 15;

-- 3. Data-quality checks
SELECT COUNT(*) AS raw_row_count FROM sales_raw;

-- Duplicate order IDs
SELECT order_id, COUNT(*) AS occurrences
FROM sales_raw
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Missing or blank values
SELECT
    SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS missing_customer_names,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_cities,
    SUM(quantity IS NULL OR quantity <= 0) AS invalid_quantities
FROM sales_raw;

-- 4. Create cleaned table (keeps one row per order_id; trims and standardizes text)
DROP TABLE IF EXISTS sales_clean;
CREATE TABLE sales_clean AS
SELECT
    order_id,
    STR_TO_DATE(order_date, '%Y-%m-%d') AS order_date,
    NULLIF(TRIM(customer_name), '') AS customer_name,
    UPPER(TRIM(city)) AS city,
    TRIM(product_name) AS product_name,
    TRIM(category) AS category,
    quantity,
    unit_price,
    discount_pct,
    UPPER(TRIM(payment_method)) AS payment_method
FROM sales_raw
WHERE order_id IS NOT NULL
  AND order_date IS NOT NULL
  AND quantity IS NOT NULL
  AND quantity > 0
  AND customer_name IS NOT NULL
  AND TRIM(customer_name) <> ''
  AND city IS NOT NULL
  AND TRIM(city) <> ''
  AND order_id IN (
      SELECT order_id
      FROM sales_raw
      GROUP BY order_id
      HAVING COUNT(*) = 1
  );

-- 5. Add calculated revenue column to analysis using expressions (no stored value)
SELECT
    order_id,
    product_name,
    quantity,
    unit_price,
    discount_pct,
    ROUND(quantity * unit_price * (1 - discount_pct), 2) AS net_revenue
FROM sales_clean
LIMIT 10;

-- 6. KPI summary
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_name) AS unique_customers,
    SUM(quantity) AS units_sold,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS total_revenue,
    ROUND(AVG(quantity * unit_price * (1 - discount_pct)), 2) AS average_order_value
FROM sales_clean;

-- 7. Revenue by category with CASE-based performance label
SELECT
    category,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS revenue,
    CASE
        WHEN SUM(quantity * unit_price * (1 - discount_pct)) >= 500000 THEN 'High'
        WHEN SUM(quantity * unit_price * (1 - discount_pct)) >= 200000 THEN 'Medium'
        ELSE 'Low'
    END AS revenue_band
FROM sales_clean
GROUP BY category
ORDER BY revenue DESC;

-- 8. Top 5 products by revenue
SELECT
    product_name,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS revenue
FROM sales_clean
GROUP BY product_name
ORDER BY revenue DESC
LIMIT 5;

-- 9. Monthly revenue using a CTE
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(quantity * unit_price * (1 - discount_pct)) AS revenue
    FROM sales_clean
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT sales_month, ROUND(revenue, 2) AS revenue
FROM monthly_sales
ORDER BY sales_month;

-- 10. Month-over-month revenue change using LAG()
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(quantity * unit_price * (1 - discount_pct)) AS revenue
    FROM sales_clean
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
monthly_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(revenue - previous_month_revenue, 2) AS revenue_change,
    ROUND(100 * (revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0), 2) AS growth_pct
FROM monthly_comparison
ORDER BY sales_month;

-- 11. Rank products within each category using ROW_NUMBER()
WITH product_revenue AS (
    SELECT
        category,
        product_name,
        SUM(quantity * unit_price * (1 - discount_pct)) AS revenue
    FROM sales_clean
    GROUP BY category, product_name
)
SELECT
    category,
    product_name,
    ROUND(revenue, 2) AS revenue,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_revenue;

-- 12. Repeat customers (more than one order)
SELECT
    customer_name,
    COUNT(*) AS order_count,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS customer_revenue
FROM sales_clean
GROUP BY customer_name
HAVING COUNT(*) > 1
ORDER BY order_count DESC, customer_revenue DESC;

-- 13. City contribution to overall revenue
WITH city_sales AS (
    SELECT city, SUM(quantity * unit_price * (1 - discount_pct)) AS revenue
    FROM sales_clean
    GROUP BY city
)
SELECT
    city,
    ROUND(revenue, 2) AS revenue,
    ROUND(100 * revenue / SUM(revenue) OVER (), 2) AS revenue_share_pct
FROM city_sales
ORDER BY revenue DESC;

-- 14. Payment method analysis
SELECT payment_method, COUNT(*) AS orders,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM sales_clean), 2) AS order_share_pct
FROM sales_clean
GROUP BY payment_method
ORDER BY orders DESC;

-- 15. Discount impact by discount band
SELECT
    CASE
        WHEN discount_pct = 0 THEN 'No discount'
        WHEN discount_pct <= 0.05 THEN 'Up to 5%'
        WHEN discount_pct <= 0.10 THEN '6% to 10%'
        ELSE 'Above 10%'
    END AS discount_band,
    COUNT(*) AS order_count,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS net_revenue
FROM sales_clean
GROUP BY discount_band
ORDER BY net_revenue DESC;
