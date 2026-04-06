-- ============================================================
--  Customer Sales Analysis — Business Queries
--  Author : T V L N Samhigna
--  Tool   : MySQL
--  Data   : 200 customers, 15 products, 955 orders
-- ============================================================

USE sales_analysis;

-- ────────────────────────────────────────────────────────────
--  SECTION 1 — REVENUE OVERVIEW
-- ────────────────────────────────────────────────────────────

-- Q1. Total revenue from completed orders
SELECT
    SUM(amount)                          AS total_revenue,
    COUNT(order_id)                      AS total_orders,
    ROUND(SUM(amount) / COUNT(DISTINCT customer_id), 2) AS revenue_per_customer
FROM orders
WHERE status = 'Completed';

-- Q2. Revenue by product category (with % contribution)
SELECT
    p.category,
    SUM(o.amount)                                          AS category_revenue,
    COUNT(o.order_id)                                      AS total_orders,
    ROUND(SUM(o.amount) * 100.0 /
          (SELECT SUM(amount) FROM orders
           WHERE status = 'Completed'), 2)                 AS revenue_contribution_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q3. Revenue by region
SELECT
    c.region,
    SUM(o.amount)                        AS total_revenue,
    COUNT(DISTINCT o.customer_id)        AS unique_customers,
    ROUND(AVG(o.amount), 2)              AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.region
ORDER BY total_revenue DESC;

-- ────────────────────────────────────────────────────────────
--  SECTION 2 — CUSTOMER SEGMENT ANALYSIS
-- ────────────────────────────────────────────────────────────

-- Q4. Revenue and average basket size by customer segment
SELECT
    c.segment,
    COUNT(DISTINCT o.customer_id)        AS total_customers,
    SUM(o.amount)                        AS total_revenue,
    ROUND(AVG(o.amount), 2)              AS avg_basket_size,
    COUNT(o.order_id)                    AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.segment
ORDER BY total_revenue DESC;

-- Q5. Top 10 highest value customers (using JOIN + ORDER BY)
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.region,
    SUM(o.amount)                        AS total_spent,
    COUNT(o.order_id)                    AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.customer_name, c.segment, c.region
ORDER BY total_spent DESC
LIMIT 10;

-- Q6. High value customers — spent more than average (HAVING + Subquery)
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    SUM(o.amount) AS total_spent
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.customer_name, c.segment
HAVING total_spent > (
    SELECT AVG(customer_total)
    FROM (
        SELECT customer_id, SUM(amount) AS customer_total
        FROM orders
        WHERE status = 'Completed'
        GROUP BY customer_id
    ) AS sub
)
ORDER BY total_spent DESC;

-- ────────────────────────────────────────────────────────────
--  SECTION 3 — MONTHLY TRENDS
-- ────────────────────────────────────────────────────────────

-- Q7. Monthly revenue trend
SELECT
    YEAR(order_date)                     AS year,
    MONTH(order_date)                    AS month,
    MONTHNAME(order_date)                AS month_name,
    SUM(amount)                          AS monthly_revenue,
    COUNT(order_id)                      AS total_orders
FROM orders
WHERE status = 'Completed'
GROUP BY YEAR(order_date), MONTH(order_date), MONTHNAME(order_date)
ORDER BY year, month;

-- Q8. Best performing month
SELECT
    MONTHNAME(order_date)                AS best_month,
    SUM(amount)                          AS revenue
FROM orders
WHERE status = 'Completed'
GROUP BY MONTHNAME(order_date), MONTH(order_date)
ORDER BY revenue DESC
LIMIT 1;

-- ────────────────────────────────────────────────────────────
--  SECTION 4 — KPI CALCULATIONS
-- ────────────────────────────────────────────────────────────

-- Q9. Region performance vs overall average (above/below benchmark)
SELECT
    c.region,
    ROUND(AVG(o.amount), 2)              AS avg_order_value,
    ROUND((SELECT AVG(amount) FROM orders
           WHERE status = 'Completed'), 2) AS overall_avg,
    CASE
        WHEN AVG(o.amount) >
             (SELECT AVG(amount) FROM orders WHERE status = 'Completed')
        THEN 'Above Average'
        ELSE 'Below Average'
    END                                  AS performance_vs_avg
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.region
ORDER BY avg_order_value DESC;

-- Q10. Return rate by product category (quality KPI)
SELECT
    p.category,
    COUNT(CASE WHEN o.status = 'Returned' THEN 1 END)    AS returned_orders,
    COUNT(o.order_id)                                     AS total_orders,
    ROUND(COUNT(CASE WHEN o.status = 'Returned' THEN 1 END)
          * 100.0 / COUNT(o.order_id), 2)                AS return_rate_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;

-- Q11. 90-day churn — customers who have NOT ordered in last 90 days
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.region,
    MAX(o.order_date)                    AS last_order_date,
    DATEDIFF('2024-10-31', MAX(o.order_date)) AS days_since_last_order
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment, c.region
HAVING days_since_last_order > 90
ORDER BY days_since_last_order DESC;

-- Q12. Product category revenue contribution with RANK
SELECT
    p.category,
    SUM(o.amount)                        AS total_revenue,
    RANK() OVER (ORDER BY SUM(o.amount) DESC) AS revenue_rank
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY p.category;
