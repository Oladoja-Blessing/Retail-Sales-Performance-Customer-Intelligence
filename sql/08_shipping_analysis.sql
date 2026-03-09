-- Shipping modes – volume, revenue, profit, margin
SELECT 
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`)          AS total_orders,
    COUNT(DISTINCT `Customer ID`)       AS unique_customers,
    ROUND(SUM(Sales), 2)                AS total_revenue,
    ROUND(SUM(Profit), 2)               AS total_profit,
    ROUND(SUM(Profit)/NULLIF(SUM(Sales),0)*100, 2) AS profit_margin_pct,
    ROUND(AVG(
   DATEDIFF(`Ship Date`, `Order Date`)
    ), 2)         AS avg_shipping_days
FROM superstore
GROUP BY `Ship Mode`
ORDER BY avg_shipping_days;

-- Shipping mode usage by region
SELECT 
    Region,
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`)          AS order_count,
    ROUND(SUM(Sales), 2)                AS revenue,
    ROUND(SUM(Profit), 2)               AS profit
FROM superstore
GROUP BY Region, `Ship Mode`
ORDER BY Region, order_count DESC;

-- Shipping mode preference by customer segment
SELECT 
    Segment,
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`)          AS order_count,
    ROUND(AVG(DATEDIFF(`Ship Date`, `Order Date`)), 2) AS avg_days_to_ship
FROM superstore
GROUP BY Segment, `Ship Mode`
ORDER BY Segment, order_count DESC;

-- Orders shipped later than average for their ship mode
WITH mode_avg AS (
    SELECT 
        `Ship Mode`,
        AVG(DATEDIFF(`Ship Date`, `Order Date`)) AS avg_days
    FROM superstore
    GROUP BY `Ship Mode`
)
SELECT 
    s.`Order ID`,
    s.`Ship Mode`,
    DATEDIFF(s.`Ship Date`, s.`Order Date`) AS actual_days,
    m.avg_days,
    ROUND(SUM(s.Profit), 2) AS order_profit
FROM superstore s
JOIN mode_avg m ON s.`Ship Mode` = m.`Ship Mode`
WHERE DATEDIFF(s.`Ship Date`, s.`Order Date`) > m.avg_days
GROUP BY s.`Order ID`, s.`Ship Mode`, actual_days, m.avg_days
ORDER BY order_profit ASC
LIMIT 20;
