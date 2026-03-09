-- Revenue, Profit & Basic KPIs by Region
SELECT
    Region,
    COUNT(DISTINCT `Order ID`)          AS total_orders,
    COUNT(DISTINCT `Customer ID`)       AS unique_customers,
    ROUND(SUM(Sales), 2)                AS total_revenue,
    ROUND(SUM(Profit), 2)               AS total_profit,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(Discount) * 100, 2)       AS avg_discount_pct
FROM superstore
GROUP BY Region
ORDER BY total_revenue DESC;

-- Top 15 States by Profit (with region context)
SELECT
    State,
    Region,
    ROUND(SUM(Sales), 2)                AS total_revenue,
    ROUND(SUM(Profit), 2)               AS total_profit,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct,
    COUNT(DISTINCT `Order ID`)          AS total_orders
FROM superstore
GROUP BY State, Region
ORDER BY total_profit DESC
LIMIT 15;

-- Top 15 States by Revenue (with region context)
SELECT
    State,
    Region,
    ROUND(SUM(Sales), 2)                AS total_revenue,
    ROUND(SUM(Profit), 2)               AS total_profit,
    IF (SUM(Profit) > 0, 'Profit', 'Loss') AS status,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct,
    COUNT(DISTINCT `Order ID`)          AS total_orders
FROM superstore
GROUP BY State, Region
ORDER BY total_profit DESC
LIMIT 15;

-- Bottom 10 States by Profit (focus on loss-making areas)
SELECT
    State,
    Region,
    ROUND(SUM(Sales), 2)                AS total_revenue,
    ROUND(SUM(Profit), 2)               AS total_profit,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(Discount) * 100, 2)       AS avg_discount_pct,
    COUNT(DISTINCT `Order ID`)          AS total_orders
FROM superstore
GROUP BY State, Region
ORDER BY total_profit ASC
LIMIT 10;

-- Year-over-Year (YoY) Revenue & Profit Growth by Region
WITH regional_annual AS (
    SELECT
        Region,
        YEAR(`Order Date`)              AS sales_year,
        ROUND(SUM(Sales), 2)            AS total_revenue,
        ROUND(SUM(Profit), 2)           AS total_profit
    FROM superstore
    GROUP BY Region, sales_year
),
regional_growth AS (
    SELECT
        Region,
        sales_year,
        total_revenue,
        total_profit,
        LAG(total_revenue) OVER (PARTITION BY Region ORDER BY sales_year) AS prev_year_revenue,
        LAG(total_profit)  OVER (PARTITION BY Region ORDER BY sales_year) AS prev_year_profit
    FROM regional_annual
)
SELECT
    Region,
    sales_year,
    total_revenue,
    prev_year_revenue,
    ROUND(
        (total_revenue - prev_year_revenue) / NULLIF(prev_year_revenue, 0) * 100,
    2) AS revenue_yoy_growth_pct,
    total_profit,
    prev_year_profit,
    ROUND(
        (total_profit - prev_year_profit) / NULLIF(prev_year_profit, 0) * 100,
    2) AS profit_yoy_growth_pct
FROM regional_growth
ORDER BY Region, sales_year;

-- Category Performance Broken Down by Region
SELECT
    Region,
    Category,
    ROUND(SUM(Sales), 2)                    AS total_revenue,
    ROUND(SUM(Profit), 2)                   AS total_profit,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct,
    COUNT(DISTINCT `Order ID`)              AS total_orders
FROM superstore
GROUP BY Region, Category
ORDER BY Region, total_revenue DESC;

-- Shipping Mode Usage & Profitability by Region
SELECT
    Region,
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`)              AS total_orders,
    ROUND(SUM(Sales), 2)                    AS total_revenue,
    ROUND(SUM(Profit), 2)                   AS total_profit,
    ROUND(AVG(Discount) * 100, 2)           AS avg_discount_pct
FROM superstore
GROUP BY Region, `Ship Mode`
ORDER BY Region, total_orders DESC;

-- Discount vs Profit Margin by Region
SELECT
    Region,
    ROUND(AVG(Discount) * 100, 2)           AS avg_discount_pct,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2) AS profit_margin_pct,
    COUNT(*)                                AS transaction_count
FROM superstore
GROUP BY Region
ORDER BY avg_discount_pct DESC;