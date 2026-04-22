-- ============================================================
-- BREW & CO — SOLUTION PAGE QUERIES
-- Run all 5 queries and note down every result
-- These numbers feed directly into Power BI Page 5
-- ============================================================


-- ============================================================
-- QUERY 1 — BASELINE: Total Revenue, Profit, Margin
-- This is your Current State number for the Waterfall Chart
-- ============================================================
SELECT 
    ROUND(SUM(Revenue), 2)                         AS Total_Revenue,
    ROUND(SUM(Profit), 2)                          AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Revenue) * 100, 1)     AS Margin_Pct
FROM brew_co_data;


-- ============================================================
-- QUERY 2 — 4 WORST MARGIN PRODUCTS
-- These are the products you recommend removing
-- Note the Margin_Pct — business average should be ~67%
-- Anything below 50% is your money leak argument
-- ============================================================
SELECT 
    Product_Name,
    Category,
    ROUND(SUM(Revenue), 2)                      AS Revenue,
    ROUND(SUM(Profit), 2)                       AS Profit,
    ROUND(SUM(Profit)/SUM(Revenue) * 100, 1)    AS Margin_Pct
FROM brew_co_data
GROUP BY Product_Name, Category
ORDER BY Margin_Pct ASC
LIMIT 4;


-- ============================================================
-- QUERY 3 — DEAD HOURS REVENUE (14:00 and 15:00)
-- This proves the staffing inefficiency argument
-- Compare this number to what 2 staff x 3 locations costs
-- ============================================================
SELECT 
    ROUND(SUM(Revenue), 2)                         AS Dead_Hour_Revenue,
    COUNT(Order_ID)                                AS Dead_Hour_Orders
FROM brew_co_data
WHERE Hour IN (14, 15);


-- ============================================================
-- QUERY 4 — SEASONAL GAP (Jan+Feb vs Apr+May)
-- The difference between these is your campaign opportunity
-- ============================================================
SELECT 
    Month_Num,
    Month,
    ROUND(SUM(Revenue), 2)                         AS Monthly_Revenue,
    ROUND(SUM(Profit), 2)                          AS Monthly_Profit
FROM brew_co_data
WHERE Month_Num IN (1, 2, 4, 5)
GROUP BY Month_Num, Month
ORDER BY Month_Num;


-- ============================================================
-- QUERY 5 — CANARY WHARF WEEKEND REVENUE
-- This proves the location inefficiency argument
-- Compare weekend vs weekday to show the 70% drop
-- ============================================================
SELECT 
    Day_of_Week,
    ROUND(SUM(Revenue), 2)                         AS Revenue,
    COUNT(Order_ID)                                AS Orders
FROM brew_co_data
WHERE Location = 'Canary Wharf'
GROUP BY Day_of_Week
ORDER BY Revenue DESC;