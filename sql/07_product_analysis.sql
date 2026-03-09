-- Top 10 most profitable products
SELECT 
    `Product Name`,
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2)          AS total_revenue,
    ROUND(SUM(Profit), 2)         AS total_profit,
    ROUND(SUM(Profit)/NULLIF(SUM(Sales),0)*100, 2) AS profit_margin_pct,
    COUNT(DISTINCT `Order ID`)    AS order_frequency,
    ROUND(AVG(Discount)*100, 2)             AS avg_discount_pct
FROM superstore
GROUP BY `Product Name`, Category, `Sub-Category`
ORDER BY total_profit DESC
LIMIT 10;

-- Bottom 10 products by profit (biggest loss makers)
SELECT 
    `Product Name`,
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2)          AS total_revenue,
    ROUND(SUM(Profit), 2)         AS total_profit,
    ROUND(SUM(Profit)/NULLIF(SUM(Sales),0)*100, 2) AS profit_margin_pct,
    ROUND(AVG(Discount)*100, 2)             AS avg_discount_pct
FROM superstore
GROUP BY `Product Name`, Category, `Sub-Category`
ORDER BY total_profit ASC
LIMIT 10;

-- Profit margin by discount level (binned)
SELECT 
    CASE 
        WHEN Discount = 0 THEN '0%'
        WHEN Discount <= 0.1 THEN '0–10%'
        WHEN Discount <= 0.2 THEN '10–20%'
        WHEN Discount <= 0.3 THEN '20–30%'
        ELSE '30%+'
    END AS discount_bin,
    COUNT(*)                      AS transactions,
    ROUND(SUM(Sales), 2)          AS total_revenue,
    ROUND(SUM(Profit), 2)         AS total_profit,
    ROUND(SUM(Profit)/NULLIF(SUM(Sales),0)*100, 2) AS avg_profit_margin_pct
FROM superstore
GROUP BY discount_bin
ORDER BY avg_profit_margin_pct DESC;

-- Most frequently ordered products (top 15)
SELECT 
    `Product Name`,
    `Sub-Category`,
    COUNT(DISTINCT `Order ID`)    AS order_count,
    COUNT(DISTINCT `Customer ID`) AS unique_customers,
    ROUND(SUM(Sales), 2)          AS total_revenue,
    ROUND(SUM(Profit), 2)         AS total_profit
FROM superstore
GROUP BY `Product Name`, `Sub-Category`
ORDER BY order_count DESC
LIMIT 15;

-- Products bought by the most repeat customers
WITH customer_product AS (
    SELECT 
        `Product Name`,
        `Customer ID`,
        COUNT(DISTINCT `Order ID`) AS times_bought
    FROM superstore
    GROUP BY `Product Name`, `Customer ID`
    HAVING times_bought > 1
)
SELECT 
    `Product Name`,
    COUNT(*)                      AS repeat_customer_count,
    ROUND(SUM(times_bought), 2)   AS times_bought_per_repeat_customer
FROM customer_product
GROUP BY `Product Name`
ORDER BY repeat_customer_count DESC
LIMIT 10;

-- Most bought products
SELECT 
        `Product Name`,
        COUNT(DISTINCT `Order ID`) AS times_bought,
        Round(SUM(Sales), 2) as total_revenue
    FROM superstore
    GROUP BY `Product Name`
    ORDER BY times_bought DESC
    LIMIT 10;
    
    -- Profit contribution by sub-category (with % of total profit)
WITH totals AS (
    SELECT ROUND(SUM(Profit), 2) AS company_total_profit
    FROM superstore
)
SELECT 
    Category,
    `Sub-Category`,
    ROUND(SUM(Profit), 2)                          AS subcat_profit,
    ROUND(SUM(Profit) / (SELECT company_total_profit FROM totals) * 100, 2) AS pct_of_total_profit
FROM superstore
GROUP BY Category, `Sub-Category`
ORDER BY subcat_profit DESC;