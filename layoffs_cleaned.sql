SELECT * 
FROM layoffs;
-- Create staging table & inserting the raw data in staging

CREATE TABLE layoffs_staging 
LIKE layoffs ;

INSERT layoffs_staging
SELECT * FROM layoffs; 

SELECT * 
FROM layoffs_staging; 

-- 1. checking for duplicates 
-- NO duplicates exists. 
-- Several companies have sevral entries but these are for different layoffs-rounds

-- 2. Standardisation of data. 

 -- Discrepancies between locations have been noticed and will be fixed 
 
 SELECT * 
 FROM layoffs_staging
 WHERE location like "London%";

UPDATE layoffs_staging
SET location = "London, Non-U.S."
WHERE location LIKE "London%";

SELECT * 
FROM layoffs_staging
WHERE location like "Bengaluru%";
 
UPDATE layoffs_staging
SET location = "Bengaluru, Non-U.S."
WHERE location like "Bengaluru%";

SELECT * 
FROM layoffs_staging
WHERE location like "Cayman Island%";

UPDATE layoffs_staging
SET LOCATION = "Cayman Islands, Non-U.S."
WHERE location like "Cayman Island%";

SELECT location 
FROM layoffs_staging
WHERE location like  "London%";

-- Trimming whitespace
SELECT company, TRIM(company)
FROM layoffs_staging; 

UPDATE layoffs_staging
SET company = TRIM(company);

 -- Formatting Dates  
 
 SELECT `date`
 FROM layoffs_staging; 
 
 UPDATE layoffs_staging
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging
MODIFY COLUMN `date` DATE;

SELECT * 
FROM layoffs_stagingdate;
 
 -- 3.Looking for Null Values & removing them if applicable
 
  SELECT *
 FROM layoffs_staging
 WHERE company IS NULL; 
 
  SELECT *
 FROM layoffs_staging
 WHERE location  IS NULL; 
 
  SELECT *
 FROM layoffs_staging
 WHERE `date` IS NULL;
 
 
 
 SELECT *
 FROM layoffs_staging
 WHERE Total_laid_off IS NULL
   OR total_laid_off = ""; 
 
 
  SELECT *
 FROM layoffs_staging
 WHERE percentage_laid_off IS NULL
   OR percentage_laid_off = ""; 
 
  SELECT *
 FROM layoffs_staging
 WHERE industry IS NULL
   OR industry = ""; 
 
  SELECT *
 FROM layoffs_staging
 WHERE `source` IS NULL
   OR `source` = ""; 
; 
 
  SELECT *
 FROM layoffs_staging
 WHERE stage IS NULL
   OR stage = "";  
 
  SELECT *
 FROM layoffs_staging
 WHERE funds_raised IS NULL
   OR funds_raised = ""; 
; 
 
  SELECT *
 FROM layoffs_staging
 WHERE country IS NULL
  OR country = ""; 
 
  SELECT *
 FROM layoffs_staging
 WHERE date_added IS NULL
 OR date_added = "" ; 
 
-- no value exists, and blank spaces seems in total_laid_off,
-- percentage_laid_off, funds_raised seem normal  

-- Deleting unncessary data 

DELETE
FROM layoffs_staging
WHERE total_laid_off = ""
AND percentage_laid_off = ""; 



-- Converting text table into INT table

-- 1. Funds_raised 

SELECT funds_raised
FROM layoffs_staging; 

SELECT *
FROM layoffs_staging
WHERE TRIM(funds_raised) = '';

UPDATE layoffs_staging
SET funds_raised = NULL
WHERE TRIM(funds_raised) = '';

SELECT funds_raised
FROM layoffs_staging
WHERE funds_raised IS NULL;

ALTER TABLE layoffs_staging
MODIFY COLUMN funds_raised INT;
-- 2. total_laid_off

SELECT total_laid_off
FROM layoffs_staging; 

SELECT *
FROM layoffs_staging
WHERE TRIM(total_laid_off) = '';

UPDATE layoffs_staging
SET total_laid_off = NULL
WHERE TRIM(total_laid_off) = '';


ALTER TABLE layoffs_staging
MODIFY COLUMN total_laid_off INT;

-- 3. percentage_laid_off 

SELECT percentage_laid_off
FROM layoffs_staging; 

SELECT *
FROM layoffs_staging
WHERE TRIM(percentage_laid_off) = '';

UPDATE layoffs_staging
SET percentage_laid_off = NULL
WHERE TRIM(percentage_laid_off) = '';

ALTER TABLE layoffs_staging
MODIFY COLUMN percentage_laid_off INT;

-- Exploratory DAta Analysis 

SELECT *
FROM layoffs_staging;

SELECT MAX(total_laid_off), MAX(percentage_laid_off) 
FROM layoffs_staging;

SELECT *
FROM layoffs_staging
WHERE percentage_laid_off = 1 
ORDER BY funds_raised DESC;

SELECT company, SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY company 
ORDER BY 2 DESC;

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging; 

SELECT industry, SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY industry 
ORDER BY 2 DESC;

 SELECT country, SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY country 
ORDER BY 2 DESC;

SELECT YEAR (`date`) , SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY YEAR (`date`) 
ORDER BY 2 DESC;


SELECT stage , SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY stage
ORDER BY 2 DESC;


SELECT company , AVG(percentage_laid_off) 
FROM layoffs_staging
GROUP BY company
ORDER BY 2 DESC;

-- Rolling Total Visulastiion 
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_staging
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL 
GROUP BY `MONTH`
ORDER BY 1 ASC; 

WITH ROLLING_TOTAL AS
(
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS total_off 
FROM layoffs_staging
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL 
GROUP BY `MONTH`
ORDER BY 1 ASC
)
SELECT `MONTH`, total_off, SUM(total_off) OVER(ORDER BY`MONTH`) AS rolling_total 
FROM ROLLING_TOTAL; 

SELECT company, SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY company 
ORDER BY 2 DESC;


SELECT company, YEAR(`date`), SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

WITH Company_Year (company, years, total_laid_off) AS
(SELECT company, YEAR(`date`), SUM(total_laid_off) 
FROM layoffs_staging
GROUP BY company, YEAR(`date`)
), Company_Year_Rank AS
(SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Company_Year
WHERE years IS NOT NULL
)
SELECT * 
FROM Company_Year_Rank
WHERE RANKING <= 5; 

