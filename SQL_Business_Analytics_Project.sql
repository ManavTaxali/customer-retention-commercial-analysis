-- Customer Retention & Commercial Performance Analysis
-- Independent SQL Business Analytics Project
-- December 2026

CREATE DATABASE customer_retention;

USE customer_retention;

USE customer_retention;

CREATE TABLE daily_performance (
    performance_date DATE PRIMARY KEY,
    calls_handled INT,
    customers_retained INT,
    save_rate_target DECIMAL(5,4),
    average_discount DECIMAL(5,4),
    discount_target DECIMAL(5,4),
    aht_seconds DECIMAL(7,2),
    aht_target_seconds DECIMAL(7,2),
    wrap DECIMAL(5,4),
    wrap_target DECIMAL(5,4),
    personal DECIMAL(5,4),
    personal_target DECIMAL(5,4),
    attendance DECIMAL(5,4),
    qa DECIMAL(5,4),
    tyre_replacement_sales INT,
    battery_replacement_sales INT,
    key_replacement_sales INT,
    european_cover_sales INT
);

SHOW TABLES;daily_performance
DESCRIBE daily_performance;

CREATE TABLE product_prices (
    product VARCHAR(100) PRIMARY KEY,
    annual_price_gbp DECIMAL(10,2)
);

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = ON;
SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE "C:\Users\taxal\OneDrive\Desktop\SQL\daily_performance.csv"
INTO TABLE daily_performance
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/daily_performance.csv'
INTO TABLE daily_performance
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT *
FROM daily_performance
LIMIT 10;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/product_prices.csv'
INTO TABLE product_prices
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT *
FROM product_prices;

SET GLOBAL local_infile = OFF;

-- Start of the project -- 
-- Question 1: Validate the reporting period
SELECT COUNT(*) AS Total_Records,
       MIN(performance_date) AS Start_Date,
       MAX(performance_date) AS End_Date
FROM daily_performance;

-- Question 2 — Duplicate Record Validation
SELECT performance_date,
       COUNT(*) AS Record_Count
FROM daily_performance
GROUP BY performance_date
HAVING COUNT(*) > 1;

-- Question 3 — Missing Value Validation
SELECT *
FROM daily_performance
WHERE calls_handled IS NULL
   OR customers_retained IS NULL
   OR average_discount IS NULL
   OR aht_seconds IS NULL;

-- Question 4: Invalid Value Validation
SELECT *
FROM daily_performance
WHERE customers_retained > calls_handled
   OR calls_handled < 0
   OR customers_retained < 0
   OR aht_seconds <= 0;

-- Question 5 — Percentage Validation
SELECT *
FROM daily_performance
WHERE average_discount NOT BETWEEN 0 AND 1
   OR attendance NOT BETWEEN 0 AND 1
   OR qa NOT BETWEEN 0 AND 1;

-- Question 6 — Data Reconciliation
 SELECT SUM(calls_handled) AS Total_Calls,
       SUM(customers_retained) AS Total_Retained
FROM daily_performance;

-- Question 7: Overall Customer Retention Rate
SELECT SUM(calls_handled) AS Total_Calls,
       SUM(customers_retained) AS Total_Retained,
       ROUND(
           SUM(customers_retained) / SUM(calls_handled) * 100, 2
       ) AS Overall_Save_Rate
FROM daily_performance;

-- Question 8 — Overall Save Rate vs Target
SELECT
    ROUND(SUM(customers_retained) / SUM(calls_handled) * 100, 2)
        AS Overall_Save_Rate,

    ROUND(AVG(save_rate_target) * 100, 2)
        AS Average_Save_Rate_Target,

    ROUND(
        (SUM(customers_retained) / SUM(calls_handled) * 100)
        - (AVG(save_rate_target) * 100), 2
    ) AS Target_Variance

FROM daily_performance;

-- Question 9 — Average Discount vs Target
SELECT
    ROUND(AVG(average_discount) * 100, 2)
        AS Average_Discount,

    ROUND(AVG(discount_target) * 100, 2)
        AS Average_Discount_Target,

    ROUND(
        (AVG(average_discount) * 100)
        - (AVG(discount_target) * 100), 2
    ) AS Discount_Variance

FROM daily_performance;

-- Question 10: Average Handling Time vs Target
SELECT
    ROUND(AVG(aht_seconds), 2)
        AS Average_AHT,

    ROUND(AVG(aht_target_seconds), 2)
        AS Average_AHT_Target,

    ROUND(
        AVG(aht_seconds) - AVG(aht_target_seconds), 2
    ) AS AHT_Variance

FROM daily_performance;

-- Question 11: Wrap Time and Personal Time Performance
SELECT
    ROUND(AVG(wrap) * 100, 2) AS Average_Wrap,

    ROUND(AVG(wrap_target) * 100, 2) AS Average_Wrap_Target,

    ROUND(AVG(wrap) * 100 - AVG(wrap_target) * 100, 2) AS Wrap_Variance,

    ROUND(AVG(personal) * 100, 2) AS Average_Personal,

    ROUND(AVG(personal_target) * 100, 2) AS Average_Personal_Target,

    ROUND(AVG(personal) * 100 - AVG(personal_target) * 100, 2) AS Personal_Variance

FROM daily_performance;

-- Question 12: Attendance and Quality Assurance
SELECT
    ROUND(AVG(attendance) * 100, 2) AS Average_Attendance,
    ROUND(AVG(qa) * 100, 2) AS Average_QA,
    ROUND(AVG(attendance) * 100 - 100, 2) AS Attendance_Variance,
    ROUND(AVG(qa) * 100 - 100, 2) AS QA_Variance
FROM daily_performance;

-- Question 13: Daily Save Rate Target Achievement
SELECT
    COUNT(*) AS Total_Working_Days,

    SUM(CASE
        WHEN customers_retained / calls_handled >= save_rate_target
        THEN 1 ELSE 0
    END) AS Target_Achieved_Days,

    SUM(CASE
        WHEN customers_retained / calls_handled < save_rate_target
        THEN 1 ELSE 0
    END) AS Target_Missed_Days,

    ROUND(SUM(CASE
        WHEN customers_retained / calls_handled >= save_rate_target
        THEN 1 ELSE 0
    END) / COUNT(*) * 100, 2) AS Target_Achievement_Percentage

FROM daily_performance;

-- Question 14: Combined KPI Target Achievement
SELECT
    COUNT(performance_date) AS Total_Working_Days,
    SUM(CASE WHEN customers_retained / calls_handled >= save_rate_target
        AND average_discount <= discount_target
        THEN 1 ELSE 0 END) AS Both_Targets_Achieved_Days,
    ROUND(SUM(CASE WHEN customers_retained / calls_handled >= save_rate_target
        AND average_discount <= discount_target
        THEN 1 ELSE 0 END) / COUNT(performance_date) * 100, 2) AS Both_Targets_Achievement_Percentage
FROM daily_performance;

-- Question 15: Monthly Customer Retention Performance
SELECT
    MONTHNAME(performance_date) AS Month,
    SUM(calls_handled) AS Total_Calls,
    SUM(customers_retained) AS Total_Retained,
    ROUND(SUM(customers_retained) / SUM(calls_handled) * 100, 2) AS Monthly_Save_Rate
FROM daily_performance
GROUP BY MONTH(performance_date), MONTHNAME(performance_date)
ORDER BY MONTH(performance_date);

-- Question 16: Monthly Save Rate vs Target
SELECT
    MONTHNAME(performance_date) AS Month,
    ROUND(SUM(customers_retained) / SUM(calls_handled) * 100, 2) AS Monthly_Save_Rate,
    ROUND(AVG(save_rate_target) * 100, 2) AS Monthly_Target,
    ROUND(SUM(customers_retained) / SUM(calls_handled) * 100 - AVG(save_rate_target) * 100, 2) AS Target_Variance
FROM daily_performance
GROUP BY MONTH(performance_date), MONTHNAME(performance_date)
ORDER BY MONTH(performance_date);

-- Question 17: Monthly AHT vs Target
SELECT
    MONTHNAME(performance_date) AS Month,
    ROUND(AVG(aht_seconds), 2) AS Average_AHT,
    ROUND(AVG(aht_target_seconds), 2) AS Average_AHT_Target,
    ROUND(AVG(aht_seconds) - AVG(aht_target_seconds), 2) AS AHT_Variance,
    CASE
        WHEN AVG(aht_seconds) <= AVG(aht_target_seconds)
        THEN 'Within Target'
        ELSE 'Above Target'
    END AS Performance_Status
FROM daily_performance
GROUP BY MONTHNAME(performance_date), MONTH(performance_date)
ORDER BY MONTH(performance_date);

-- Question 18: Monthly Discount Performance vs Target
SELECT
    MONTHNAME(performance_date) AS Month,
    ROUND(AVG(average_discount) * 100, 2) AS Average_Discount,
    ROUND(AVG(discount_target) * 100, 2) AS Average_Discount_Target,
    ROUND((AVG(average_discount) - AVG(discount_target)) * 100, 2) AS Discount_Variance,
    CASE
        WHEN AVG(average_discount) <= AVG(discount_target)
        THEN 'Within Target'
        ELSE 'Above Target'
    END AS Performance_Status
FROM daily_performance
GROUP BY MONTH(performance_date), MONTHNAME(performance_date)
ORDER BY MONTH(performance_date);

-- Question 19: Month-on-Month Customer Retention Trend
SELECT
    Month,
    ROUND(Monthly_Save_Rate, 2) AS Monthly_Save_Rate,
    ROUND(LAG(Monthly_Save_Rate) OVER (ORDER BY Month_Number), 2) AS Previous_Month_Save_Rate,
    ROUND(Monthly_Save_Rate - LAG(Monthly_Save_Rate) OVER (ORDER BY Month_Number), 2) AS MoM_Change
FROM (
    SELECT
        MONTH(performance_date) AS Month_Number,
        MONTHNAME(performance_date) AS Month,
        SUM(customers_retained) / SUM(calls_handled) * 100 AS Monthly_Save_Rate
    FROM daily_performance
    GROUP BY MONTH(performance_date), MONTHNAME(performance_date)
) AS Monthly_Data
ORDER BY Month_Number;

-- Question 20: Monthly Customer Retention Ranking
SELECT
    Month,
    ROUND(Monthly_Save_Rate, 2) AS Monthly_Save_Rate,
    RANK() OVER (ORDER BY Monthly_Save_Rate DESC) AS Performance_Rank
FROM (
    SELECT
        MONTH(performance_date) AS Month_Number,
        MONTHNAME(performance_date) AS Month,
        SUM(customers_retained) / SUM(calls_handled) * 100 AS Monthly_Save_Rate
    FROM daily_performance
    GROUP BY MONTH(performance_date), MONTHNAME(performance_date)
) AS Monthly_Data
ORDER BY Performance_Rank, Month_Number;

-- Question 21: Total Product Sales and Commercial Value
SELECT
    SUM(d.tyre_replacement_sales) AS Total_Tyre_Sales,
    SUM(d.battery_replacement_sales) AS Total_Battery_Sales,
    SUM(d.key_replacement_sales) AS Total_Key_Sales,
    SUM(d.european_cover_sales) AS Total_European_Sales,

    SUM(
        d.tyre_replacement_sales +
        d.battery_replacement_sales +
        d.key_replacement_sales +
        d.european_cover_sales
    ) AS Total_Products_Sold,

    ROUND(
        SUM(d.tyre_replacement_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'Tyre Replacement') +
        SUM(d.battery_replacement_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'Battery Replacement') +
        SUM(d.key_replacement_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'Key Replacement') +
        SUM(d.european_cover_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'European Cover'),
        2
    ) AS Total_Annual_Sales_Value_GBP

FROM daily_performance AS d;

-- Question 22: Product-Wise Sales and Revenue Analysis
SELECT
    d.Product,
    d.Total_Units_Sold,
    p.annual_price_gbp AS Annual_Price_GBP,
    ROUND(d.Total_Units_Sold * p.annual_price_gbp, 2) AS Total_Sales_Value_GBP
FROM (
    SELECT
        'Tyre Replacement' AS Product,
        SUM(tyre_replacement_sales) AS Total_Units_Sold
    FROM daily_performance

    UNION ALL

    SELECT
        'Battery Replacement' AS Product,
        SUM(battery_replacement_sales) AS Total_Units_Sold
    FROM daily_performance

    UNION ALL

    SELECT
        'Key Replacement' AS Product,
        SUM(key_replacement_sales) AS Total_Units_Sold
    FROM daily_performance

    UNION ALL

    SELECT
        'European Cover' AS Product,
        SUM(european_cover_sales) AS Total_Units_Sold
    FROM daily_performance
) AS d
INNER JOIN product_prices AS p
    ON d.Product = p.product
ORDER BY Total_Sales_Value_GBP DESC;

-- Question 23: Monthly Product Sales Performance
SELECT
    MONTHNAME(d.performance_date) AS Month,
    SUM(d.tyre_replacement_sales) AS Tyre_Sales,
    SUM(d.battery_replacement_sales) AS Battery_Sales,
    SUM(d.key_replacement_sales) AS Key_Sales,
    SUM(d.european_cover_sales) AS European_Sales,
    SUM(d.tyre_replacement_sales) +
    SUM(d.battery_replacement_sales) +
    SUM(d.key_replacement_sales) +
    SUM(d.european_cover_sales) AS Total_Products_Sold
FROM daily_performance AS d
GROUP BY MONTH(d.performance_date), MONTHNAME(d.performance_date)
ORDER BY MONTH(d.performance_date);

-- Question 24: Monthly Commercial Revenue Analysis
SELECT
    MONTHNAME(d.performance_date) AS Month,

    SUM(d.tyre_replacement_sales) +
    SUM(d.battery_replacement_sales) +
    SUM(d.key_replacement_sales) +
    SUM(d.european_cover_sales) AS Total_Products_Sold,

    ROUND(
        SUM(d.tyre_replacement_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'Tyre Replacement') +

        SUM(d.battery_replacement_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'Battery Replacement') +

        SUM(d.key_replacement_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'Key Replacement') +

        SUM(d.european_cover_sales) *
            (SELECT annual_price_gbp FROM product_prices WHERE product = 'European Cover'),
        2
    ) AS Total_Sales_Value_GBP

FROM daily_performance AS d
GROUP BY MONTH(d.performance_date), MONTHNAME(d.performance_date)
ORDER BY MONTH(d.performance_date);

-- Question 25: Product Sales Contribution Percentage
SELECT
    d.Product,
    d.Total_Units_Sold,
    ROUND(
        d.Total_Units_Sold /
        SUM(d.Total_Units_Sold) OVER () * 100,
        2
    ) AS Sales_Contribution_Percentage
FROM (
    SELECT
        'Tyre Replacement' AS Product,
        SUM(tyre_replacement_sales) AS Total_Units_Sold
    FROM daily_performance

    UNION ALL

    SELECT
        'Battery Replacement' AS Product,
        SUM(battery_replacement_sales) AS Total_Units_Sold
    FROM daily_performance

    UNION ALL

    SELECT
        'Key Replacement' AS Product,
        SUM(key_replacement_sales) AS Total_Units_Sold
    FROM daily_performance

    UNION ALL

    SELECT
        'European Cover' AS Product,
        SUM(european_cover_sales) AS Total_Units_Sold
    FROM daily_performance
) AS d
ORDER BY Sales_Contribution_Percentage DESC;

-- Question 26: High-Volume, Low-Retention Days
SELECT
    performance_date AS Performance_Date,
    calls_handled AS Calls_Handled,
    ROUND(customers_retained / calls_handled * 100, 2) AS Daily_Save_Rate
FROM daily_performance
WHERE
    calls_handled > (
        SELECT AVG(calls_handled)
        FROM daily_performance
    )
    AND
    customers_retained / calls_handled * 100 < (
        SELECT SUM(customers_retained) / SUM(calls_handled) * 100
        FROM daily_performance
    )
ORDER BY calls_handled DESC;

-- Question 27: Monthly Retention Target Consistency
SELECT
    MONTHNAME(performance_date) AS Month,

    COUNT(*) AS Total_Working_Days,

    SUM(
        CASE
            WHEN customers_retained / calls_handled >= save_rate_target
            THEN 1
            ELSE 0
        END
    ) AS Target_Achieved_Days,

    ROUND(
        SUM(
            CASE
                WHEN customers_retained / calls_handled >= save_rate_target
                THEN 1
                ELSE 0
            END
        ) / COUNT(*) * 100,
        2
    ) AS Target_Achievement_Percentage

FROM daily_performance
GROUP BY MONTH(performance_date), MONTHNAME(performance_date)
ORDER BY Target_Achievement_Percentage DESC;

-- Question 28: Consecutive Days of Below-Target Retention
SELECT
    Performance_Date,
    ROUND(Daily_Save_Rate * 100, 2) AS Daily_Save_Rate,
    ROUND(Previous_Day_Save_Rate * 100, 2) AS Previous_Day_Save_Rate,
    ROUND(Daily_Target * 100, 2) AS Daily_Target
FROM (
    SELECT
        performance_date AS Performance_Date,
        customers_retained / calls_handled AS Daily_Save_Rate,
        save_rate_target AS Daily_Target,

        LAG(customers_retained / calls_handled)
            OVER (ORDER BY performance_date) AS Previous_Day_Save_Rate,

        LAG(save_rate_target)
            OVER (ORDER BY performance_date) AS Previous_Day_Target

    FROM daily_performance
) AS d
WHERE
    Daily_Save_Rate < Daily_Target
    AND Previous_Day_Save_Rate < Previous_Day_Target
ORDER BY Performance_Date;

-- Question 29: Top 5 Lowest-Performing Days
SELECT
    performance_date AS Performance_Date,
    calls_handled AS Calls_Handled,
    ROUND(customers_retained / calls_handled * 100, 2) AS Daily_Save_Rate,
    ROUND(save_rate_target * 100, 2) AS Save_Rate_Target,
    ROUND(
        customers_retained / calls_handled * 100
        - save_rate_target * 100,
        2
    ) AS Target_Variance,
    ROUND(average_discount * 100, 2) AS Average_Discount,
    aht_seconds AS AHT_Seconds
FROM daily_performance
ORDER BY Daily_Save_Rate ASC
LIMIT 5;


-- Question 30: Monthly Business Performance Dashboard
SELECT
    MONTHNAME(performance_date) AS Month,

    SUM(calls_handled) AS Total_Calls,

    SUM(customers_retained) AS Total_Retained,

    ROUND(
        SUM(customers_retained) / SUM(calls_handled) * 100,
        2
    ) AS Monthly_Save_Rate,

    ROUND(
        AVG(save_rate_target) * 100,
        2
    ) AS Save_Rate_Target,

    ROUND(
        (SUM(customers_retained) / SUM(calls_handled) * 100)
        - (AVG(save_rate_target) * 100),
        2
    ) AS Save_Rate_Variance,

    ROUND(
        AVG(average_discount) * 100,
        2
    ) AS Average_Discount,

    ROUND(
        AVG(aht_seconds),
        2
    ) AS Average_AHT,

    SUM(tyre_replacement_sales) +
    SUM(battery_replacement_sales) +
    SUM(key_replacement_sales) +
    SUM(european_cover_sales) AS Total_Products_Sold,

    CASE
        WHEN SUM(customers_retained) / SUM(calls_handled)
             >= AVG(save_rate_target)
        THEN 'Above Target'
        ELSE 'Below Target'
    END AS Retention_Status

FROM daily_performance
GROUP BY
    MONTH(performance_date),
    MONTHNAME(performance_date)
ORDER BY
    MONTH(performance_date);


