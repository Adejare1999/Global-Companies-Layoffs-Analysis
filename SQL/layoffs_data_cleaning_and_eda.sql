-- ================================================================
-- PROJECT: COMPANY LAYOFFS DATA CLEANING AND EXPLORATORY DATA ANALYSIS
-- DATABASE: MySQL 8.0
-- TOOL: MySQL WORKBENCH
-- AUTHOR: SHAMSUDEEN BASHIR
--
-- PROJECT OBJECTIVES:
-- 1. Remove duplicate records.
-- 2. Standardize inconsistent data.
-- 3. Handle NULL and blank values.
-- 4. Remove unnecessary columns and irrelevant records.
-- 5. Perform Exploratory Data Analysis (EDA).
-- 6. Identify meaningful business trends and insights.
--
-- IMPORTANT:
-- The original layoffs table is preserved.
-- All cleaning operations are performed on a staging table.
-- ================================================================


-- ================================================================
-- SECTION 1: DATA CLEANING
-- ================================================================


-- STEP 1: CREATE A STAGING TABLE
-- Create a copy of the original dataset to protect raw data.

SELECT *
FROM layoffs;

-- Remove an existing staging table if this script is rerun.
-- The original layoffs table will not be affected.

DROP TABLE IF EXISTS layoffs_staging;

-- Create a staging table with the same structure as the original.

CREATE TABLE layoffs_staging
LIKE layoffs;

-- Add a temporary column to identify duplicate records.

ALTER TABLE layoffs_staging
ADD COLUMN row_num INT;

-- Copy the original records into the staging table.
-- ROW_NUMBER() assigns a number to each record within
-- groups of identical records.

INSERT INTO layoffs_staging
(
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    date,
    stage,
    country,
    funds_raised_millions,
    row_num
)
SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    date,
    stage,
    country,
    funds_raised_millions,
    ROW_NUMBER() OVER (
        PARTITION BY
            company,
            location,
            industry,
            total_laid_off,
            percentage_laid_off,
            date,
            stage,
            country,
            funds_raised_millions
    ) AS row_num
FROM layoffs;

-- Review the copied dataset.

SELECT *
FROM layoffs_staging;


-- ================================================================
-- STEP 2: IDENTIFY AND REMOVE DUPLICATES
-- ================================================================

-- Identify records that appear more than once.

SELECT *
FROM layoffs_staging
WHERE row_num > 1;

-- Examine a specific company to investigate duplicate records.

SELECT *
FROM layoffs_staging
WHERE company = 'Cazoo';

-- Remove duplicate records while retaining one copy.

DELETE
FROM layoffs_staging
WHERE row_num > 1;

-- Verify that no duplicates remain according to our criteria.

SELECT *
FROM layoffs_staging
WHERE row_num > 1;


-- ================================================================
-- STEP 3: STANDARDIZE THE DATA
-- Correct inconsistent formatting and values.
-- ================================================================

-- 3.1 Remove unnecessary spaces from company names.

SELECT
    company,
    TRIM(company) AS standardized_company
FROM layoffs_staging;

UPDATE layoffs_staging
SET company = TRIM(company);

-- 3.2 Examine industry values.

SELECT DISTINCT industry
FROM layoffs_staging
ORDER BY industry;

-- Identify inconsistent cryptocurrency industry names.

SELECT *
FROM layoffs_staging
WHERE industry LIKE 'crypto%';

-- Standardize cryptocurrency industry names.

UPDATE layoffs_staging
SET industry = 'Crypto'
WHERE LOWER(TRIM(industry)) LIKE 'crypto%';

-- 3.3 Examine location values.

SELECT DISTINCT location
FROM layoffs_staging
ORDER BY location;

-- 3.4 Examine country values.

SELECT DISTINCT country
FROM layoffs_staging
ORDER BY country;

-- Remove unnecessary trailing full stops from country names.

SELECT
    country,
    TRIM(TRAILING '.' FROM TRIM(country)) AS standardized_country
FROM layoffs_staging;

UPDATE layoffs_staging
SET country = TRIM(TRAILING '.' FROM TRIM(country));

-- 3.5 Standardize date values.

-- Inspect the original dates and their converted values.

SELECT
    date,
    STR_TO_DATE(date, '%Y-%m-%d') AS converted_date
FROM layoffs_staging;

-- Identify dates that cannot be converted using YYYY-MM-DD.

SELECT *
FROM layoffs_staging
WHERE date IS NOT NULL
AND TRIM(date) <> ''
AND STR_TO_DATE(TRIM(date), '%Y-%m-%d') IS NULL;

-- IMPORTANT:
-- Check the result above before proceeding.
-- Resolve any invalid date formats before converting the column.

-- Convert the text-based dates into MySQL DATE values.

UPDATE layoffs_staging
SET date = STR_TO_DATE(TRIM(date), '%Y-%m-%d')
WHERE date IS NOT NULL
AND TRIM(date) <> '';

-- Change the date column data type from TEXT to DATE.

ALTER TABLE layoffs_staging
MODIFY COLUMN date DATE;

-- Review the standardized dataset.

SELECT *
FROM layoffs_staging;


-- ================================================================
-- STEP 4: HANDLE NULL AND BLANK VALUES
-- ================================================================

-- 4.1 Identify records where both layoff measurements are missing.

SELECT *
FROM layoffs_staging
WHERE total_laid_off IS NULL
AND (
    percentage_laid_off IS NULL
    OR TRIM(percentage_laid_off) = ''
);

-- 4.2 Identify missing or blank industry values.

SELECT *
FROM layoffs_staging
WHERE industry IS NULL
OR TRIM(industry) = '';

-- Examine industry information for Airbnb.

SELECT *
FROM layoffs_staging
WHERE company = 'Airbnb';

-- 4.3 Identify companies with one consistent industry
-- within the same company and location.

SELECT
    company,
    location,
    MAX(industry) AS industry,
    COUNT(DISTINCT industry) AS industry_count
FROM layoffs_staging
WHERE industry IS NOT NULL
AND TRIM(industry) <> ''
GROUP BY
    company,
    location
HAVING COUNT(DISTINCT industry) = 1;

-- 4.4 Populate missing industry values using reliable matches.
-- Matching by company and location helps avoid incorrect updates.

UPDATE layoffs_staging AS t1
JOIN (
    SELECT
        company,
        location,
        MAX(industry) AS industry
    FROM layoffs_staging
    WHERE industry IS NOT NULL
    AND TRIM(industry) <> ''
    GROUP BY
        company,
        location
    HAVING COUNT(DISTINCT industry) = 1
) AS t2
ON t1.company = t2.company
AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
OR TRIM(t1.industry) = '';

-- 4.5 Convert remaining blank industry values into NULL.

UPDATE layoffs_staging
SET industry = NULL
WHERE TRIM(industry) = '';

-- Review remaining missing industry values.

SELECT *
FROM layoffs_staging
WHERE industry IS NULL;

-- 4.6 Remove records where both layoff measurements are missing.
-- Such records cannot contribute to the main layoff analysis.

DELETE
FROM layoffs_staging
WHERE total_laid_off IS NULL
AND (
    percentage_laid_off IS NULL
    OR TRIM(percentage_laid_off) = ''
);

-- Verify the removal of records with both measures missing.

SELECT *
FROM layoffs_staging
WHERE total_laid_off IS NULL
AND (
    percentage_laid_off IS NULL
    OR TRIM(percentage_laid_off) = ''
);


-- ================================================================
-- STEP 5: REMOVE UNNECESSARY COLUMNS
-- ================================================================

-- Remove the temporary row number column.

ALTER TABLE layoffs_staging
DROP COLUMN row_num;

-- Review the final cleaned dataset.

SELECT *
FROM layoffs_staging;

-- Count the total number of records after cleaning.

SELECT
    COUNT(*) AS total_cleaned_records
FROM layoffs_staging;

-- Check for remaining duplicates using the original
-- nine-column duplicate identification criteria.

SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    date,
    stage,
    country,
    funds_raised_millions,
    COUNT(*) AS duplicate_count
FROM layoffs_staging
GROUP BY
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    date,
    stage,
    country,
    funds_raised_millions
HAVING COUNT(*) > 1;


-- ================================================================
-- SECTION 2: EXPLORATORY DATA ANALYSIS (EDA)
-- ================================================================

-- The following queries analyze the cleaned dataset
-- to identify trends and patterns in company layoffs.


-- STEP 1: VIEW THE CLEANED DATASET

SELECT *
FROM layoffs_staging;


-- STEP 2: FIND THE HIGHEST NUMBER OF EMPLOYEES LAID OFF

SELECT
    MAX(total_laid_off) AS highest_single_record_layoff
FROM layoffs_staging;


-- STEP 3: FIND THE HIGHEST PERCENTAGE OF EMPLOYEES LAID OFF

SELECT
    MAX(
        CAST(NULLIF(TRIM(percentage_laid_off), '') AS DECIMAL(10,4))
    ) AS highest_percentage_laid_off
FROM layoffs_staging;


-- STEP 4: IDENTIFY COMPANIES THAT LAID OFF 100% OF THEIR WORKFORCE

SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    date,
    funds_raised_millions
FROM layoffs_staging
WHERE CAST(NULLIF(TRIM(percentage_laid_off), '') AS DECIMAL(10,4)) = 1
ORDER BY total_laid_off DESC;


-- STEP 5: COMPANIES WITH THE HIGHEST TOTAL LAYOFFS

SELECT
    company,
    SUM(total_laid_off) AS total_employees_laid_off
FROM layoffs_staging
GROUP BY company
ORDER BY total_employees_laid_off DESC;


-- STEP 6: COMPANIES THAT LAID OFF 100% OF THEIR WORKFORCE
-- Rank them by the total number of employees laid off.

SELECT
    company,
    SUM(total_laid_off) AS total_employees_laid_off
FROM layoffs_staging
WHERE CAST(NULLIF(TRIM(percentage_laid_off), '') AS DECIMAL(10,4)) = 1
GROUP BY company
ORDER BY total_employees_laid_off DESC;


-- STEP 7: COMPANIES WITH THE HIGHEST FUNDS RAISED
-- Among companies that recorded 100% layoffs.

SELECT
    company,
    MAX(funds_raised_millions) AS funds_raised_millions
FROM layoffs_staging
WHERE CAST(NULLIF(TRIM(percentage_laid_off), '') AS DECIMAL(10,4)) = 1
GROUP BY company
ORDER BY funds_raised_millions DESC;


-- STEP 8: IDENTIFY THE PERIOD COVERED BY THE DATASET

SELECT
    MIN(date) AS first_layoff_date,
    MAX(date) AS last_layoff_date
FROM layoffs_staging;


-- STEP 9: INDUSTRIES WITH THE HIGHEST TOTAL LAYOFFS

SELECT
    industry,
    SUM(total_laid_off) AS total_employees_laid_off
FROM layoffs_staging
GROUP BY industry
ORDER BY total_employees_laid_off DESC;


-- STEP 10: COUNTRIES WITH THE HIGHEST TOTAL LAYOFFS

SELECT
    country,
    SUM(total_laid_off) AS total_employees_laid_off
FROM layoffs_staging
GROUP BY country
ORDER BY total_employees_laid_off DESC;


-- STEP 11: TOTAL LAYOFFS BY YEAR

SELECT
    YEAR(date) AS layoff_year,
    SUM(total_laid_off) AS total_employees_laid_off
FROM layoffs_staging
WHERE date IS NOT NULL
GROUP BY YEAR(date)
ORDER BY layoff_year;


-- STEP 12: TOTAL LAYOFFS BY COMPANY STAGE

SELECT
    stage,
    SUM(total_laid_off) AS total_employees_laid_off
FROM layoffs_staging
GROUP BY stage
ORDER BY total_employees_laid_off DESC;


-- STEP 13: MONTHLY LAYOFF TREND

SELECT
    DATE_FORMAT(date, '%Y-%m') AS layoff_month,
    SUM(total_laid_off) AS monthly_layoffs
FROM layoffs_staging
WHERE date IS NOT NULL
GROUP BY DATE_FORMAT(date, '%Y-%m')
ORDER BY layoff_month;


-- STEP 14: CALCULATE THE MONTHLY ROLLING TOTAL
-- This calculates the cumulative number of layoffs over time.

WITH monthly_layoffs AS (
    SELECT
        DATE_FORMAT(date, '%Y-%m') AS layoff_month,
        SUM(total_laid_off) AS monthly_total
    FROM layoffs_staging
    WHERE date IS NOT NULL
    GROUP BY DATE_FORMAT(date, '%Y-%m')
)

SELECT
    layoff_month,
    monthly_total,
    SUM(monthly_total) OVER (
        ORDER BY layoff_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS rolling_total
FROM monthly_layoffs
ORDER BY layoff_month;


-- STEP 15: RANK THE TOP FIVE COMPANIES WITH THE HIGHEST
-- NUMBER OF LAYOFFS EACH YEAR.

WITH company_year AS (
    SELECT
        company,
        YEAR(date) AS layoff_year,
        SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging
    WHERE date IS NOT NULL
    GROUP BY
        company,
        YEAR(date)
),

company_year_rank AS (
    SELECT
        company,
        layoff_year,
        total_laid_off,
        DENSE_RANK() OVER (
            PARTITION BY layoff_year
            ORDER BY total_laid_off DESC
        ) AS ranking
    FROM company_year
)

SELECT
    company,
    layoff_year,
    total_laid_off,
    ranking
FROM company_year_rank
WHERE ranking <= 5
ORDER BY
    layoff_year,
    ranking;


-- ================================================================
-- END OF PROJECT
-- DATA CLEANING AND EXPLORATORY DATA ANALYSIS COMPLETED
-- ================================================================