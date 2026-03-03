-- Check table date columns
SELECT * FROM superstore;

-- Add new DATE columns
ALTER TABLE superstore
    ADD COLUMN `Order_Date` DATE NULL AFTER `Order ID`,
    ADD COLUMN `Ship_Date`  DATE NULL AFTER `Ship Mode`;

-- 	Toggle safe update mode off
SET SQL_SAFE_UPDATES = 0;

-- Convert and copy the data (mm/dd/yyyy format from Superstore)
UPDATE superstore
SET 
    `Order_Date` = STR_TO_DATE(`Order Date`, '%m/%d/%Y'),
    `Ship_Date`  = STR_TO_DATE(`Ship Date`,  '%m/%d/%Y');

-- Check for failed conversions
SELECT COUNT(*) 
FROM superstore 
WHERE `Order_Date` IS NULL AND `Order Date` IS NOT NULL
   OR `Ship_Date`  IS NULL AND `Ship Date`  IS NOT NULL;

-- Drop the old VARCHAR columns
ALTER TABLE superstore
    DROP COLUMN `Order Date`,
    DROP COLUMN `Ship Date`;

-- Rename the new ones to match original naming style
ALTER TABLE superstore
    RENAME COLUMN `Order_Date` TO `Order Date`,
    RENAME COLUMN `Ship_Date`  TO `Ship Date`;

-- Toggle safe update mode on
SET SQL_SAFE_UPDATES = 1;

-- select * from superstore;