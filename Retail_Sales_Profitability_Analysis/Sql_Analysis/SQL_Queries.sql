/*CREATE TABLE superstore
(
    row_id INT,
    order_id VARCHAR(30),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(50),
    customer_id VARCHAR(30),
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(50),
    product_id VARCHAR(30),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(255),
    sales NUMERIC(12,2),
    quantity INT,
    discount NUMERIC(5,2),
    profit NUMERIC(12,2)
);
*/


SELECT COUNT(*) AS total_records
FROM superstore;



SELECT *
FROM superstore
LIMIT 10;



SELECT order_date, ship_date
FROM superstore
LIMIT 10;



SELECT DISTINCT category
FROM superstore;



SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM superstore;


--  where clause --


SELECT
    order_id,
    product_name,
    sales,
    profit
FROM superstore
WHERE profit < 0
ORDER BY profit ASC;



SELECT
    order_id,
    customer_name,
    sales
FROM superstore
WHERE sales BETWEEN 500 AND 1000
ORDER BY sales DESC;



SELECT
    product_name,
    category,
    sales,
    profit
FROM superstore
WHERE category IN ('Furniture', 'Technology');



SELECT
    customer_name,
    city,
    region
FROM superstore
WHERE customer_name LIKE 'A%';



SELECT
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS average_sales,
    COUNT(*) AS total_records
FROM superstore;



SELECT
    MAX(sales) AS highest_sales,
    MIN(sales) AS lowest_sales,
    MAX(profit) AS highest_profit,
    MIN(profit) AS lowest_profit
FROM superstore;



SELECT
    product_name,
    category,
    sales,
    profit
FROM superstore
ORDER BY sales DESC
LIMIT 10;



SELECT
    order_id,
    product_name,
    sales,
    discount,
    profit
FROM superstore
ORDER BY profit ASC
LIMIT 10;

-- Group by --

 
SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore
GROUP BY category
ORDER BY total_sales DESC;


SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore
GROUP BY region
ORDER BY total_sales DESC;


SELECT
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore
GROUP BY segment
ORDER BY total_sales DESC;


SELECT
    region,
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore
GROUP BY region, category
ORDER BY region, total_sales DESC;


-- having --

SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales
FROM superstore
GROUP BY category
HAVING SUM(sales) > 100000
ORDER BY total_sales DESC;


SELECT
    sub_category,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore
GROUP BY sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit ASC;


SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales
FROM superstore
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) > 5
ORDER BY total_orders DESC;


-- case when --


SELECT
    order_id,
    product_name,
    sales,
    profit,
    CASE
        WHEN profit > 0 THEN 'Profitable'
        WHEN profit < 0 THEN 'Loss'
        ELSE 'Break Even'
    END AS profit_status
FROM superstore;


SELECT
    product_name,
    discount,
    CASE
        WHEN discount = 0 THEN 'No Discount'
        WHEN discount <= 0.20 THEN 'Low Discount'
        WHEN discount <= 0.40 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_category
FROM superstore;


SELECT
    SUM(CASE WHEN discount = 0 THEN sales ELSE 0 END)
        AS no_discount_sales,

    SUM(CASE WHEN discount > 0 AND discount <= 0.20 THEN sales ELSE 0 END)
        AS low_discount_sales,

    SUM(CASE WHEN discount > 0.20 AND discount <= 0.40 THEN sales ELSE 0 END)
        AS medium_discount_sales,

    SUM(CASE WHEN discount > 0.40 THEN sales ELSE 0 END)
        AS high_discount_sales

FROM superstore;


-- SUBQUERY --

SELECT
    product_name,
    sales
FROM superstore
WHERE sales > (
    SELECT AVG(sales)
    FROM superstore
)
ORDER BY sales DESC;


SELECT
    order_id,
    product_name,
    category,
    sales
FROM superstore
WHERE sales > (
    SELECT AVG(sales)
    FROM superstore
    WHERE category = 'Furniture'
)
ORDER BY sales DESC;



SELECT DISTINCT
    customer_id,
    customer_name
FROM superstore
WHERE customer_id IN (
    SELECT customer_id
    FROM superstore
    WHERE category = 'Technology'
)
ORDER BY customer_name;



SELECT
    s1.product_name,
    s1.category,
    s1.sales
FROM superstore s1
WHERE s1.sales > (
    SELECT AVG(s2.sales)
    FROM superstore s2
    WHERE s2.category = s1.category
)
ORDER BY s1.category, s1.sales DESC;


-- CTE --


WITH category_sales AS (
    SELECT
        category,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY category
)
SELECT
    category,
    ROUND(total_sales, 2) AS total_sales
FROM category_sales
WHERE total_sales > 100000
ORDER BY total_sales DESC;



WITH regional_sales AS (
    SELECT
        region,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY region
),

regional_profit AS (
    SELECT
        region,
        SUM(profit) AS total_profit
    FROM superstore
    GROUP BY region
)

SELECT
    rs.region,
    ROUND(rs.total_sales, 2) AS total_sales,
    ROUND(rp.total_profit, 2) AS total_profit
FROM regional_sales rs
JOIN regional_profit rp
    ON rs.region = rp.region
ORDER BY total_profit DESC;


WITH category_sales AS (
    SELECT
        category,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY category
),

overall_sales AS (
    SELECT SUM(sales) AS grand_total
    FROM superstore
)

SELECT
    cs.category,
    ROUND(cs.total_sales, 2) AS total_sales,

    ROUND(
        (cs.total_sales / os.grand_total) * 100,
        2
    ) AS sales_percentage

FROM category_sales cs
CROSS JOIN overall_sales os
ORDER BY sales_percentage DESC;


-- wINDOW FUNCTION --


SELECT
    product_name,
    category,
    sales,
    SUM(sales) OVER(PARTITION BY category) AS category_sales
FROM superstore;



SELECT
    product_name,
    category,
    sales,

    ROW_NUMBER() OVER(
        PARTITION BY category
        ORDER BY sales DESC
    ) AS row_num

FROM superstore;


WITH subcategory_profit AS (
    SELECT
        sub_category,
        SUM(profit) AS total_profit
    FROM superstore
    GROUP BY sub_category
)

SELECT
    sub_category,
    ROUND(total_profit, 2) AS total_profit,

    RANK() OVER(
        ORDER BY total_profit DESC
    ) AS profit_rank,

    DENSE_RANK() OVER(
        ORDER BY total_profit DESC
    ) AS dense_profit_rank

FROM subcategory_profit;


WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
),

sales_comparison AS (
    SELECT
        sales_month,
        total_sales,

        LAG(total_sales) OVER(
            ORDER BY sales_month
        ) AS previous_month_sales

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS current_sales,
    ROUND(previous_month_sales, 2) AS previous_sales,

    ROUND(
        total_sales - previous_month_sales,
        2
    ) AS sales_difference,

    ROUND(
        100.0 * (total_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0),
        2
    ) AS growth_percentage

FROM sales_comparison
ORDER BY sales_month;WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
),

sales_comparison AS (
    SELECT
        sales_month,
        total_sales,

        LAG(total_sales) OVER(
            ORDER BY sales_month
        ) AS previous_month_sales

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS current_sales,
    ROUND(previous_month_sales, 2) AS previous_sales,

    ROUND(
        total_sales - previous_month_sales,
        2
    ) AS sales_difference,

    ROUND(
        100.0 * (total_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0),
        2
    ) AS growth_percentage

FROM sales_comparison
ORDER BY sales_month;



WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS current_sales,

    ROUND(
        LEAD(total_sales) OVER(
            ORDER BY sales_month
        ), 2
    ) AS next_month_sales

FROM monthly_sales
ORDER BY sales_month;