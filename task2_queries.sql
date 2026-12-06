-- ApexPlanet Task 2: SQL for Data Extraction
-- SQLite compatible. Run scripts/setup_database.py before executing these queries.

-- 1. SELECT: inspect the dataset
SELECT * FROM sales LIMIT 10;

-- 2. WHERE + ORDER BY: highest-value transactions
SELECT order_id, order_date, customer_name, product_name, sales, profit
FROM sales
WHERE sales > 500
ORDER BY sales DESC
LIMIT 20;

-- 3. GROUP BY: sales and profit by category
SELECT category,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM sales
GROUP BY category
ORDER BY total_sales DESC;

-- 4. HAVING: customers with at least 10 order lines
SELECT customer_id, customer_name,
       COUNT(*) AS order_lines,
       ROUND(SUM(sales), 2) AS total_spend
FROM sales
GROUP BY customer_id, customer_name
HAVING COUNT(*) >= 10
ORDER BY total_spend DESC;

-- 5. JOIN: connect sales to customer dimension
SELECT c.customer_name, c.segment,
       ROUND(SUM(s.sales), 2) AS total_sales
FROM sales AS s
JOIN customers AS c ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY total_sales DESC
LIMIT 10;

-- 6. JOIN: connect sales to product dimension
SELECT p.product_name, p.category, p.sub_category,
       ROUND(SUM(s.sales), 2) AS total_sales
FROM sales AS s
JOIN products AS p ON s.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_sales DESC
LIMIT 5;

-- 7. Subquery: products whose total sales are above the average product sales
SELECT product_id, product_name, total_sales
FROM (
    SELECT product_id, product_name, SUM(sales) AS total_sales
    FROM sales
    GROUP BY product_id, product_name
) AS product_totals
WHERE total_sales > (
    SELECT AVG(product_sales)
    FROM (
        SELECT SUM(sales) AS product_sales
        FROM sales
        GROUP BY product_id
    )
)
ORDER BY total_sales DESC;

-- 8. CTE: monthly sales trend
WITH monthly_sales AS (
    SELECT strftime('%Y-%m', order_date) AS sales_month,
           SUM(sales) AS total_sales
    FROM sales
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT sales_month, ROUND(total_sales, 2) AS total_sales
FROM monthly_sales
ORDER BY sales_month;

-- 9. Window functions: rank products by sales within each category
SELECT category, product_name, total_sales,
       RANK() OVER (PARTITION BY category ORDER BY total_sales DESC) AS sales_rank,
       ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_sales DESC) AS row_num
FROM (
    SELECT category, product_name, SUM(sales) AS total_sales
    FROM sales
    GROUP BY category, product_name
)
ORDER BY category, sales_rank;

-- 10. Window functions: month-over-month change using LAG and LEAD
WITH monthly_sales AS (
    SELECT strftime('%Y-%m', order_date) AS sales_month,
           SUM(sales) AS total_sales
    FROM sales
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT sales_month,
       ROUND(total_sales, 2) AS total_sales,
       ROUND(LAG(total_sales) OVER (ORDER BY sales_month), 2) AS previous_month_sales,
       ROUND(LEAD(total_sales) OVER (ORDER BY sales_month), 2) AS next_month_sales
FROM monthly_sales
ORDER BY sales_month;

-- 11. Customer segmentation by spend (additional business question)
WITH customer_spend AS (
    SELECT customer_id, customer_name, segment, SUM(sales) AS total_spend
    FROM sales
    GROUP BY customer_id, customer_name, segment
)
SELECT customer_id, customer_name, segment,
       ROUND(total_spend, 2) AS total_spend,
       CASE
           WHEN total_spend >= 5000 THEN 'High Value'
           WHEN total_spend >= 2000 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS spend_group
FROM customer_spend
ORDER BY total_spend DESC;

-- 12. Reusable views
DROP VIEW IF EXISTS category_sales_view;
CREATE VIEW category_sales_view AS
SELECT category,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM sales
GROUP BY category;

DROP VIEW IF EXISTS monthly_sales_view;
CREATE VIEW monthly_sales_view AS
SELECT strftime('%Y-%m', order_date) AS sales_month,
       ROUND(SUM(sales), 2) AS total_sales
FROM sales
GROUP BY strftime('%Y-%m', order_date);

-- View examples
SELECT * FROM category_sales_view ORDER BY total_sales DESC;
SELECT * FROM monthly_sales_view ORDER BY sales_month;
