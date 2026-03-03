-- Row count
SELECT COUNT(*) AS total_rows FROM superstore;

-- NULL checks on critical columns
SELECT
    SUM(CASE WHEN `Ship Date`    IS NULL THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN `Order Date`  IS NULL THEN 1 ELSE 0 END) AS null_order_date,
    SUM(CASE WHEN `Customer ID` IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN Sales       IS NULL THEN 1 ELSE 0 END) AS null_sales,
    SUM(CASE WHEN Profit      IS NULL THEN 1 ELSE 0 END) AS null_profit
FROM superstore;

-- Duplicate check
SELECT `Order ID`, `Customer ID`, `Product ID`, Quantity, COUNT(*) AS occurrences
FROM superstore
GROUP BY `Order ID`, `Customer ID`, `Product ID`, Quantity
HAVING COUNT(*) > 1;


-- Date range and ship-before-order check
SELECT MIN(`Order Date`) AS earliest_order, MAX(`Order Date`) AS latest_order FROM superstore;
SELECT `Order ID`, `Order Date`, `Ship Date` FROM superstore WHERE `Ship Date` < `Order Date`;

-- Distinct value checks
SELECT DISTINCT Segment FROM superstore ORDER BY segment;
SELECT DISTINCT state, COUNT(city) AS number_of_cities FROM superstore GROUP BY state;
SELECT DISTINCT Category FROM superstore ORDER BY category;
SELECT DISTINCT `Sub-Category` FROM superstore ORDER BY `sub-category`;

-- Numeric sanity checks
SELECT COUNT(*) AS bad_quantity FROM superstore WHERE quantity <= 0;
SELECT MIN(discount) AS min_disc, MAX(discount) AS max_disc FROM superstore;

-- Summary statistics
SELECT
    ROUND(MIN(sales), 2)  AS min_sales,
    ROUND(MAX(sales), 2)  AS max_sales,
    ROUND(AVG(sales), 2)  AS avg_sales,
    ROUND(MIN(profit), 2) AS min_profit,
    ROUND(MAX(profit), 2) AS max_profit,
    ROUND(AVG(profit), 2) AS avg_profit
FROM superstore;

-- Trim whitespace from text columns
UPDATE orders
SET segment      = TRIM(segment),
    region       = TRIM(region),
    category     = TRIM(category),
    sub_category = TRIM(sub_category);

SELECT COUNT(*) AS final_row_count FROM orders;