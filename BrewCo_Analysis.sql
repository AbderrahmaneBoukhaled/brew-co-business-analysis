-- ============================================================
-- TABLE: brew_co_data
-- COLUMNS: Order_ID, Date, Hour, Day_of_Week, Month_Num, Month,
--          Customer_ID, Location, Product_Name, Category,
--          Unit_Price, Unit_Cost, Revenue, Cost, Profit
-- ============================================================


-- ============================================================
-- 1) WORST-PERFORMING PRODUCTS (lowest total revenue)
-- ============================================================
SELECT
    Product_Name,
    Category,
    COUNT(Order_ID)            AS Total_Orders,
    ROUND(SUM(Revenue), 2)     AS Total_Revenue,
    ROUND(SUM(Profit), 2)      AS Total_Profit
FROM brew_co_data
GROUP BY Product_Name, Category
ORDER BY Total_Revenue ASC
LIMIT 8;


-- ============================================================
-- 2) LOWEST PROFIT MARGIN PRODUCTS (the real money leaks)
-- ============================================================
SELECT
    Product_Name,
    Category,
    ROUND(SUM(Revenue), 2)                          AS Total_Revenue,
    ROUND(SUM(Cost), 2)                             AS Total_Cost,
    ROUND(SUM(Profit), 2)                           AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Revenue)) * 100, 1)    AS Margin_Pct
FROM brew_co_data
GROUP BY Product_Name, Category
ORDER BY Margin_Pct ASC;


-- ============================================================
-- 3) REVENUE & PROFIT BY CATEGORY
-- ============================================================
SELECT
    Category,
    COUNT(Order_ID)                                                            AS Total_Transactions,
    ROUND(SUM(Revenue), 2)                                                     AS Total_Revenue,
    ROUND(SUM(Profit), 2)                                                      AS Total_Profit,
    ROUND((SUM(Revenue) / (SELECT SUM(Revenue) FROM brew_co_data)) * 100, 1)   AS Revenue_Share_Pct,
    ROUND((SUM(Profit) / SUM(Revenue)) * 100, 1)                               AS Margin_Pct
FROM brew_co_data
GROUP BY Category
ORDER BY Total_Revenue DESC;


-- ============================================================
-- 4a) REVENUE BY MONTH (seasonal trend)
-- ============================================================
SELECT
    Month_Num,
    Month,
    COUNT(Order_ID)            AS Total_Orders,
    ROUND(SUM(Revenue), 2)     AS Monthly_Revenue,
    ROUND(SUM(Profit), 2)      AS Monthly_Profit
FROM brew_co_data
GROUP BY Month_Num, Month
ORDER BY Month_Num;


-- ============================================================
-- 4b) REVENUE BY HOUR (dead hours finder)
-- ============================================================
SELECT
    Hour,
    COUNT(Order_ID)                                                             AS Total_Orders,
    ROUND(SUM(Revenue), 2)                                                      AS Total_Revenue,
    ROUND(AVG(Revenue), 2)                                                      AS Avg_Revenue_Per_Transaction,
    ROUND((SUM(Revenue) / (SELECT SUM(Revenue) FROM brew_co_data)) * 100, 2)    AS Revenue_Share_Pct
FROM brew_co_data
GROUP BY Hour
ORDER BY Hour;


-- ============================================================
-- 4c) REVENUE BY DAY OF WEEK
-- ============================================================
SELECT
    Day_of_Week,
    COUNT(Order_ID)            AS Total_Orders,
    ROUND(SUM(Revenue), 2)     AS Total_Revenue,
    ROUND(SUM(Profit), 2)      AS Total_Profit
FROM brew_co_data
GROUP BY Day_of_Week
ORDER BY Total_Revenue DESC;


-- ============================================================
-- 5) COST vs REVENUE ANALYSIS
--    Flag items where cost > 40% of selling price
-- ============================================================
SELECT
    Product_Name,
    Category,
    ROUND(AVG(Unit_Price), 2)                          AS Avg_Selling_Price,
    ROUND(AVG(Unit_Cost), 2)                           AS Avg_Unit_Cost,
    ROUND(AVG(Unit_Cost) / AVG(Unit_Price) * 100, 1)   AS Cost_As_Pct_Of_Price,
    ROUND(AVG(Unit_Price) - AVG(Unit_Cost), 2)         AS Gross_Profit_Per_Unit,
    CASE
        WHEN AVG(Unit_Cost) / AVG(Unit_Price) > 0.45 THEN 'HIGH COST - REVIEW'
        WHEN AVG(Unit_Cost) / AVG(Unit_Price) > 0.35 THEN 'MODERATE - MONITOR'
        ELSE 'HEALTHY'
    END AS Cost_Flag
FROM brew_co_data
GROUP BY Product_Name, Category
ORDER BY Cost_As_Pct_Of_Price DESC;


-- ============================================================
-- BONUS: Pareto - Top 20% products vs bottom 80%
-- ============================================================
WITH ranked AS (
    SELECT
        Product_Name,
        ROUND(SUM(Revenue), 2)                          AS Total_Revenue,
        NTILE(5) OVER (ORDER BY SUM(Revenue) DESC)      AS Quintile
    FROM brew_co_data
    GROUP BY Product_Name
)
SELECT
    CASE WHEN Quintile = 1 THEN 'Top 20%' ELSE 'Bottom 80%' END   AS Product_Tier,
    COUNT(*)                                                        AS Num_Products,
    ROUND(SUM(Total_Revenue), 2)                                    AS Total_Revenue,
    ROUND(SUM(Total_Revenue) / (SELECT SUM(Revenue) FROM brew_co_data) * 100, 1) AS Revenue_Share_Pct
FROM ranked
GROUP BY CASE WHEN Quintile = 1 THEN 'Top 20%' ELSE 'Bottom 80%' END;
