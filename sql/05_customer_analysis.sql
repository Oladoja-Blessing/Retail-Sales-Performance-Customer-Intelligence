-- Revenue per customer (Top 10)
SELECT
    `Customer ID`,
    `Customer Name`,
    segment,
    COUNT(DISTINCT `Order ID`) AS total_orders,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(AVG(Sales), 2) AS avg_order_value
FROM superstore
GROUP BY `Customer ID`,
    `Customer Name`,
    Segment
ORDER BY total_revenue DESC
LIMIT 10;

-- Top 10% customers by revenue contribution + contribution %
WITH customer_revenue AS (
    SELECT
        `Customer ID`,
        `Customer Name`,
        Segment,
        ROUND(SUM(Sales), 2) AS total_revenue
    FROM superstore
    GROUP BY `Customer ID`, `Customer Name`, Segment
),
total AS (
    SELECT SUM(total_revenue) AS grand_total_revenue
    FROM customer_revenue
),
ranked AS (
    SELECT 
        *,
        PERCENT_RANK() OVER (ORDER BY total_revenue DESC) AS pct_rank,
        ROUND(total_revenue / (SELECT grand_total_revenue FROM total) * 100, 2) AS revenue_contribution_pct
    FROM customer_revenue
)
SELECT 
    `Customer ID`,
    `Customer Name`,
    Segment,
    total_revenue,
    revenue_contribution_pct,
    ROUND(pct_rank * 100, 2) AS percentile_rank
FROM ranked
WHERE pct_rank <= 0.10
ORDER BY total_revenue DESC;

-- Average Order Value (AOV) by Customer Segment
-- AOV = Total Revenue ÷ Number of Unique Orders per segment
SELECT 
        Segment,
        ROUND(SUM(Sales), 2) AS total_revenue,
        ROUND(SUM(Profit), 2) AS total_profit,
        ROUND(SUM(Sales) / NULLIF(COUNT(DISTINCT `Order ID`), 0), 2) AS avg_order_value,
        ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore
GROUP BY Segment
ORDER BY avg_order_value DESC;

-- Overall repeat rate
SELECT 
    'Overall' AS category,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / 
        COUNT(*) * 100, 
    2) AS repeat_rate_pct
FROM (
    SELECT 
        COUNT(DISTINCT `Order ID`) AS order_count
    FROM superstore
    GROUP BY `Customer ID`
) t;

-- Top 10 customers by number of orders (repeaters)
SELECT 
    `Customer ID`,
    `Customer Name`,
    ROUND(SUM(Sales), 2)  AS total_revenue,
    COUNT(DISTINCT `Order ID`) AS order_count,
    ROUND(
        (COUNT(DISTINCT `Order ID`) - 1.0) / COUNT(DISTINCT `Order ID`) * 100, 
    2) AS repeat_percentage
FROM superstore
GROUP BY `Customer ID`, `Customer Name`
ORDER BY order_count DESC
LIMIT 10;

-- Revenue contribution by segment over time
SELECT
    YEAR(`order date`) AS year,
    segment,
    ROUND(SUM(sales), 2)   AS total_revenue,
    ROUND(SUM(profit), 2)   AS total_profit
FROM superstore
GROUP BY YEAR(`order date`), segment
ORDER BY year, total_revenue DESC;

-- Top 10 customers overall
SELECT
    `customer name`, segment, region,
    COUNT(DISTINCT `order id`)  AS total_orders,
    ROUND(SUM(sales), 2)      AS total_revenue,
    ROUND(SUM(profit), 2)     AS total_profit,
    ROUND(MAX(discount), 2) AS discount
FROM superstore
GROUP BY `customer name`, segment, region
ORDER BY total_revenue DESC
LIMIT 10;