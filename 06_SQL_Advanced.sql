USE world;

-- SUBQURY - It is like placing one query into another, it is not really a new code. So you can maybe cal countries with population more than average
-- So for eg if you want countrises with pop less than avg, you put the whole avg syntax in the bracket
SELECT Name,
       Continent,
       Population
FROM country
WHERE Population < (
    SELECT AVG(Population)
    FROM country
)
ORDER BY Population ASC;

-- If there are 2 WHERE quesries you can use AND 
SELECT Name,
       Continent,
       Population
FROM country
WHERE Continent = 'Asia'
AND Population > (
    SELECT AVG(Population)
    FROM country
    WHERE Continent = 'Asia'
)
ORDER BY Population DESC;


-- Using it with MAX Function
SELECT Name,
       Continent,
       Population
FROM country
WHERE Continent = 'Africa'
AND Population = (
    SELECT MAX(Population)
    FROM country
    WHERE Continent = 'Africa'
);

-- Using it with IN
SELECT Name,
       Continent,
       Population
FROM country
WHERE Code IN (
    SELECT CountryCode
    FROM countrylanguage
    WHERE Language = 'English'
    AND IsOfficial = 'T'
)
ORDER BY Population DESC;

-- Using it with NOT IN 
SELECT Name,
       Continent,
       Population
FROM country
WHERE Code NOT IN (
    SELECT CountryCode
    FROM countrylanguage
    WHERE Language = 'English'
    AND IsOfficial = 'T'
)
ORDER BY Population DESC;

-- You can also use a subquery inside SELECT
SELECT Name,
       Continent,
       LifeExpectancy,
       (SELECT AVG(LifeExpectancy)
        FROM country) AS Average_Life_Expectancy
FROM country
WHERE LifeExpectancy IS NOT NULL
ORDER BY LifeExpectancy DESC;

-- What if you want to do a minus or addition
SELECT Name,
       Continent,
       Population,
       (SELECT AVG(Population)
        FROM country) AS Average_Population,
       Population - (
           SELECT AVG(Population)
           FROM country
       ) AS Population_Difference
FROM country
ORDER BY Population_Difference DESC;

-- Subqueries inside FROM 
-- This creates a temporary result that the outer query treats as a table. It is called a derived table.
SELECT Continent,
       Average_Life_Expectancy
FROM (
    SELECT Continent,
           AVG(LifeExpectancy) AS Average_Life_Expectancy
    FROM country
    GROUP BY Continent
) AS Life_Expectancy_Data
WHERE Average_Life_Expectancy > 70
ORDER BY Average_Life_Expectancy DESC;  -- (You can also use HAVING Function)


-- UNION and UNION ALL 
-- Both are used to combine the results of two or more SELECT queries vertically.
-- UNION: Combines results and removes duplicate rows.
-- UNION ALL: Combines results and retains duplicate rows.
--  UNION Question
SELECT Name, Continent, Population
FROM country
WHERE Continent = 'Africa'

UNION

SELECT Name, Continent, Population
FROM country
WHERE Continent = 'Europe'
ORDER BY Population DESC;

-- UNION ALL Question (This will include duplicates)
SELECT Name, Continent, Population
FROM country
WHERE Continent = 'Asia'

UNION ALL

SELECT Name, Continent, Population
FROM country
WHERE Population > 100000000
ORDER BY Population DESC;


-- CTEs i.e. Common table expressions 
-- A CTE creates a temporary named result that can be referenced within the same SQL statement.
-- We first create a table using WITH and then query it as if it were a table.
-- Question 112: Basic CTE
WITH Life_Expectancy_Data AS (
    SELECT Continent,
           AVG(LifeExpectancy) AS Average_Life_Expectancy
    FROM country
    GROUP BY Continent
)

SELECT *
FROM Life_Expectancy_Data
WHERE Average_Life_Expectancy > 70
ORDER BY Average_Life_Expectancy DESC;

-- Another example
WITH Population_Data AS (
    SELECT Continent,
           SUM(Population) AS Total_Population
    FROM country
    GROUP BY Continent
)

SELECT *
FROM Population_Data
WHERE Total_Population > 500000000
ORDER BY Total_Population DESC;

-- Another example
WITH Country_Data AS (
    SELECT Continent,
           COUNT(*) AS Total_Countries
    FROM country
    GROUP BY Continent
)

SELECT *
FROM Country_Data
WHERE Total_Countries > 30
ORDER BY Total_Countries DESC;

-- WINDOWS Function
-- ROW_NUMBER() - This assigns a unique sequential number to each row.
-- USE it with OVER Function
SELECT Name,
       Continent,
       LifeExpectancy,
       ROW_NUMBER() OVER (ORDER BY LifeExpectancy DESC) AS Row_Num
FROM country
WHERE LifeExpectancy IS NOT NULL;

-- RANK() and DENSE_RANK()
-- The difference between these functions becomes apparent when two rows have identical values.
-- RANK(): Gives tied values the same rank but skips subsequent positions.
-- DENSE_RANK(): Gives tied values the same rank without skipping positions.
SELECT Name,
       Continent,
       LifeExpectancy,
       RANK() OVER (ORDER BY LifeExpectancy DESC) AS Country_Rank,
       DENSE_RANK() OVER (ORDER BY LifeExpectancy DESC) AS Dense_Rank
FROM country
WHERE LifeExpectancy IS NOT NULL;

-- PARTITION BY allows us to perform window calculations separately within each group.
SELECT Name,
       Continent,
       LifeExpectancy,
       DENSE_RANK() OVER (
           PARTITION BY Continent
           ORDER BY LifeExpectancy DESC
       ) AS Continent_Rank
FROM country
WHERE LifeExpectancy IS NOT NULL;


-- Running Totals - A running total calculates the cumulative value as we move through each row.
-- We use Code here in this examle
SELECT Name,
       Continent,
       GNP,
       SUM(GNP) OVER (
           ORDER BY GNP DESC, Code
       ) AS Running_GNP
FROM country
ORDER BY GNP DESC, Code;

-- LAG() and LEAD() 
-- LAG(): Retrieves a value from the previous row.
-- LEAD(): Retrieves a value from the next row.
SELECT Name,
       Continent,
       GNP,
       LAG(GNP) OVER (
           ORDER BY GNP DESC, Code
       ) AS Previous_GNP,
       LEAD(GNP) OVER (
           ORDER BY GNP DESC, Code
       ) AS Next_GNP
FROM country
ORDER BY GNP DESC, Code; -- We added Code purely as a tie-breaker. It is not a special SQL function or keyword.