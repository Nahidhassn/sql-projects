/* ==========================================================
   VIDEO GAME SALES ANALYSIS USING MYSQL

   Author       : Nahid
   Project Type : SQL Portfolio Project
   Dataset      : video_game_sales (sales in millions of units)
   Tool         : MySQL
   Objective    : Find which games, genres, platforms, publishers
                  and regions drive global video game sales.

   Concepts Used:
   - SELECT, WHERE, GROUP BY, HAVING
   - CASE WHEN
   - Aggregate Functions
   - Subqueries
   - CTE
   - Window Functions: ROW_NUMBER(), RANK(), LAG()
========================================================== */

CREATE DATABASE IF NOT EXISTS video_game_sales_db;
USE video_game_sales_db;

-- 1. Data overview
SELECT * FROM video_game_sales LIMIT 10;

SELECT
    COUNT(*)                  AS total_rows,
    COUNT(DISTINCT Name)      AS unique_games,
    COUNT(DISTINCT Platform)  AS unique_platforms,
    COUNT(DISTINCT Genre)     AS unique_genres,
    COUNT(DISTINCT Publisher) AS unique_publishers
FROM video_game_sales;

-- 2. Data quality check (missing / placeholder values)
SELECT
    SUM(Year IS NULL OR CAST(Year AS CHAR) IN ('', 'N/A'))        AS missing_year,
    SUM(Publisher IS NULL OR Publisher IN ('', 'N/A', 'Unknown')) AS missing_publisher
FROM video_game_sales;

-- 2b. Data cleaning (run once)
-- Year was imported as TEXT because 271 rows contain 'N/A'.
-- Step 1: turn 'N/A' into NULL, Step 2: convert the column to INT.
SET SQL_SAFE_UPDATES = 0;
UPDATE video_game_sales SET Year = NULL WHERE Year = 'N/A';
ALTER TABLE video_game_sales MODIFY Year INT;
SET SQL_SAFE_UPDATES = 1;

-- 3. Sales summary statistics
SELECT
    ROUND(SUM(Global_Sales), 2) AS total_global_sales_m,
    ROUND(AVG(Global_Sales), 3) AS avg_sales_per_title_m,
    MAX(Global_Sales)           AS highest_sales_m,
    MIN(Global_Sales)           AS lowest_sales_m
FROM video_game_sales;

/* TOP 10 ANALYSIS: GROUP BY, ORDER BY, LIMIT, WHERE */

-- 2.1 Top 10 best-selling games (all platforms combined)
SELECT Name, ROUND(SUM(Global_Sales), 2) AS total_global_sales_m
FROM video_game_sales
GROUP BY Name
ORDER BY total_global_sales_m DESC
LIMIT 10;

-- 2.2 Top 10 publishers
SELECT Publisher, ROUND(SUM(Global_Sales), 2) AS total_global_sales_m
FROM video_game_sales
GROUP BY Publisher
ORDER BY total_global_sales_m DESC
LIMIT 10;

-- 2.3 Top 10 genres
SELECT Genre, ROUND(SUM(Global_Sales), 2) AS total_global_sales_m
FROM video_game_sales
GROUP BY Genre
ORDER BY total_global_sales_m DESC
LIMIT 10;

-- 2.4 Top 10 platforms
SELECT Platform, ROUND(SUM(Global_Sales), 2) AS total_global_sales_m
FROM video_game_sales
GROUP BY Platform
ORDER BY total_global_sales_m DESC
LIMIT 10;

-- 2.5 Top 10 years by sales
SELECT Year, ROUND(SUM(Global_Sales), 2) AS total_global_sales_m
FROM video_game_sales
WHERE Year IS NOT NULL AND CAST(Year AS CHAR) NOT IN ('', 'N/A')
GROUP BY Year
ORDER BY total_global_sales_m DESC
LIMIT 10;

/* MARKET SHARE AND REGIONAL ANALYSIS */

-- 3.1 Market share by genre (% of total global sales)
SELECT
    Genre,
    ROUND(SUM(Global_Sales), 2) AS total_sales_m,
    ROUND(SUM(Global_Sales) * 100 / SUM(SUM(Global_Sales)) OVER (), 2) AS share_pct
FROM video_game_sales
GROUP BY Genre
ORDER BY total_sales_m DESC;

-- 3.2 Sales by region
SELECT
    ROUND(SUM(NA_Sales), 2)    AS north_america_m,
    ROUND(SUM(EU_Sales), 2)    AS europe_m,
    ROUND(SUM(JP_Sales), 2)    AS japan_m,
    ROUND(SUM(Other_Sales), 2) AS other_regions_m
FROM video_game_sales;

-- 3.3 Genre preference by region
SELECT
    Genre,
    ROUND(SUM(NA_Sales), 2)    AS na_m,
    ROUND(SUM(EU_Sales), 2)    AS eu_m,
    ROUND(SUM(JP_Sales), 2)    AS jp_m,
    ROUND(SUM(Other_Sales), 2) AS other_m
FROM video_game_sales
GROUP BY Genre
ORDER BY SUM(Global_Sales) DESC;

/* CASE WHEN, HAVING AND SUBQUERY */

-- 4.1 Sales category segmentation (High >= 10M | Medium >= 1M | Low < 1M)
WITH categorized AS (
    SELECT
        Name,
        Global_Sales,
        CASE
            WHEN Global_Sales >= 10 THEN 'High Sales'
            WHEN Global_Sales >= 1  THEN 'Medium Sales'
            ELSE 'Low Sales'
        END AS Sales_Category
    FROM video_game_sales
)
SELECT
    Sales_Category,
    COUNT(*) AS total_games,
    ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (), 2) AS pct_of_games
FROM categorized
GROUP BY Sales_Category
ORDER BY total_games;

-- 4.2 HAVING: publishers with more than 100M total sales
SELECT
    Publisher,
    COUNT(*)                    AS total_titles,
    ROUND(SUM(Global_Sales), 2) AS total_sales_m
FROM video_game_sales
GROUP BY Publisher
HAVING SUM(Global_Sales) > 100
ORDER BY total_sales_m DESC;

-- 4.3 Subquery: games selling above the overall average
SELECT Name, Platform, Global_Sales
FROM video_game_sales
WHERE Global_Sales > (SELECT AVG(Global_Sales) FROM video_game_sales)
ORDER BY Global_Sales DESC
LIMIT 20;

/* CTE AND WINDOW FUNCTIONS: RANK(), ROW_NUMBER(), LAG() */

-- 5.1 Publisher ranking
WITH publisher_sales AS (
    SELECT Publisher, SUM(Global_Sales) AS total_sales
    FROM video_game_sales
    GROUP BY Publisher
),
publisher_ranking AS (
    SELECT
        Publisher,
        ROUND(total_sales, 2) AS total_sales_m,
        RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
    FROM publisher_sales
)
SELECT * FROM publisher_ranking
WHERE sales_rank <= 10
ORDER BY sales_rank;

-- 5.2 Best-selling game inside each genre
WITH ranked AS (
    SELECT
        Genre, Name, Platform, Global_Sales,
        ROW_NUMBER() OVER (PARTITION BY Genre ORDER BY Global_Sales DESC) AS rn
    FROM video_game_sales
)
SELECT Genre, Name, Platform, Global_Sales
FROM ranked
WHERE rn = 1
ORDER BY Global_Sales DESC;

-- 5.3 Year-over-year sales growth
WITH yearly AS (
    SELECT Year, SUM(Global_Sales) AS total_sales
    FROM video_game_sales
    WHERE Year IS NOT NULL AND Year <= 2016
    GROUP BY Year
)
SELECT
    Year,
    ROUND(total_sales, 2) AS total_sales_m,
    ROUND((total_sales - LAG(total_sales) OVER (ORDER BY Year))
          * 100 / LAG(total_sales) OVER (ORDER BY Year), 2) AS yoy_growth_pct
FROM yearly
ORDER BY Year;

