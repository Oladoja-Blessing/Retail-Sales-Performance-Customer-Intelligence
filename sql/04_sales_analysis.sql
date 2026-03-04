-- Overall summary
SELECT
    COUNT(DISTINCT `order id`) AS total_orders,
    COUNT(DISTINCT `customer id`) AS total_customers,
    SUM(Quantity) AS total_quantity_sold,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(sales), 2) AS avg_order_value
FROM superstore;

-- Annual performance
SELECT
    YEAR(`order date`) AS year,
    COUNT(DISTINCT `order id`) AS total_orders,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM superstore
GROUP BY YEAR(`order date`)
ORDER BY year;

-- Monthly revenue trend
SELECT
    DATE_FORMAT(`order date`, '%m') AS month,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM superstore
GROUP BY DATE_FORMAT(`order date`, '%m')
ORDER BY month;

-- Weekly revenue trend
SELECT
    DAYNAME(`Order Date`) AS day_of_week,
    COUNT(DISTINCT `Order ID`) AS num_orders,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    -- Average order value = total sales / number of unique orders
    ROUND(SUM(Sales) / NULLIF(COUNT(DISTINCT `Order ID`), 0), 2) AS avg_order_value
FROM superstore
GROUP BY day_of_week
ORDER BY FIELD(day_of_week,
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');

-- Month-over-month revenue growth
WITH monthly_revenue AS (
    SELECT
		DATE_FORMAT(`Order Date`, '%Y') AS year,
        DATE_FORMAT(`Order Date`, '%Y-%m') AS month,
        ROUND(SUM(Sales), 2) AS total_revenue
    FROM superstore
    GROUP BY DATE_FORMAT(`Order Date`, '%Y'), DATE_FORMAT(`Order Date`, '%Y-%m')
)
SELECT
	year,
    month,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY month)) /
        NULLIF(LAG(total_revenue) OVER (ORDER BY month), 0) * 100,
    2) AS mom_growth_pct
FROM monthly_revenue
ORDER BY month;

-- Year-over-year revenue growth
WITH yearly_revenue AS (
    SELECT
        DATE_FORMAT(`Order Date`, '%Y') AS year,
        ROUND(SUM(Sales), 2) AS total_revenue
    FROM superstore
    GROUP BY DATE_FORMAT(`Order Date`, '%Y')
)
SELECT
    year,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY year) AS prev_year_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY year)) /
        NULLIF(LAG(total_revenue) OVER (ORDER BY year), 0) * 100,
    2) AS yoy_growth_pct
FROM yearly_revenue
ORDER BY year;

-- Running total of revenue
WITH monthly AS (
    SELECT
        YEAR(`order date`) AS year,
        DATE_FORMAT(`order date`, '%Y-%m') AS month,
        ROUND(SUM(sales), 2) AS monthly_revenue
    FROM superstore
    GROUP BY YEAR(`order date`), DATE_FORMAT(`order date`, '%Y-%m')
)
SELECT
    year, month, monthly_revenue,
    ROUND(SUM(monthly_revenue) OVER (
        PARTITION BY year ORDER BY month
    ), 2) AS running_total
FROM monthly
ORDER BY month;

-- Revenue and profit by category
SELECT
    category,
    COUNT(DISTINCT `order id`) AS total_orders,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM superstore
GROUP BY category
ORDER BY total_revenue DESC;

-- Top 10 most profitable sub-categories
SELECT
    category, `sub-category`,
    ROUND(SUM(sales), 2)  AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM superstore
GROUP BY `sub-category`, category
ORDER BY total_profit DESC
LIMIT 10;

-- Bottom 5 sub-categories by profit
SELECT
    category,
    `sub-category`,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(AVG(Discount), 2) AS avg_discount,
    COUNT(*) AS total_orders
FROM superstore
GROUP BY category, `sub-category`
ORDER BY total_profit ASC
LIMIT 5;

-- Impact of discount bands on profit margin
SELECT
    CASE
        WHEN discount = 0       THEN '0% - No Discount'
        WHEN discount <= 0.10   THEN '1-10%'
        WHEN discount <= 0.20   THEN '11-20%'
        WHEN discount <= 0.30   THEN '21-30%'
        ELSE 'Over 30%'
    END                                          AS discount_band,
    COUNT(*)                                     AS total_orders,
    ROUND(SUM(sales), 2)                         AS total_revenue,
    ROUND(SUM(profit), 2)                        AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2)     AS profit_margin_pct
FROM superstore
GROUP BY discount_band
ORDER BY discount_band;

-- Top 10 best-selling products by revenue
SELECT
   `product name` , `sub-category`,
    ROUND(SUM(sales), 2)                         AS total_revenue,
    ROUND(SUM(profit), 2)                        AS total_profit,
    SUM(quantity)                                AS units_sold,
    ROUND(AVG(Discount), 2) 					 AS avg_discount
FROM superstore
GROUP BY `product name` , `sub-category`
ORDER BY total_revenue DESC
LIMIT 10;

-- Running total of profit
WITH monthly AS (
    SELECT
        YEAR(`order date`) AS year,
        DATE_FORMAT(`order date`, '%Y-%m') AS month,
        ROUND(SUM(profit), 2) AS monthly_profit
    FROM superstore
    GROUP BY YEAR(`order date`), DATE_FORMAT(`order date`, '%Y-%m')
)
SELECT
    year, month, monthly_profit,
    ROUND(SUM(monthly_profit) OVER (
        PARTITION BY year ORDER BY month 
    ), 2) AS running_total
FROM monthly
ORDER BY month;

-- Profitability status
WITH summary AS (
    SELECT ROUND(SUM(Profit), 2) AS total_profit
    FROM superstore
)
SELECT
    total_profit,
    CASE 
        WHEN total_profit > 0 THEN 'Overall Profitable'
        WHEN total_profit < 0 THEN 'Overall Loss-Making'
        ELSE 'Break-even'
    END AS profitability_status
FROM summary;