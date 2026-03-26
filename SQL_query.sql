-- Netflix project

DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix
(
    show_id      VARCHAR(6),
    type         VARCHAR(10),
    title        VARCHAR(250),
    director     VARCHAR(550),
    casts        VARCHAR(1050),
    country      VARCHAR(550),
    date_added   VARCHAR(55),
    release_year INT,
    rating       VARCHAR(15),
    duration     VARCHAR(15),
    listed_in    VARCHAR(250),
    description  VARCHAR(550)
);

SELECT * FROM netflix;


SELECT 
	COUNT (*) as total_content
FROM netflix;	

SELECT
	DISTINCT type
FROM netflix;	

SELECT * FROM netflix;

-- ------------------------------------------------------------
-- #01 - How many movies and TV shows are there?
-- Count separately how many records are of type Movie and
-- how many are TV Show. Use GROUP BY on the type column
-- and display the total for each one.
-- ------------------------------------------------------------

SELECT * FROM netflix;

SELECT
	type,
	COUNT (*) as count_type
FROM netflix
GROUP BY type;
 
 
 
-- ------------------------------------------------------------
-- #02 - Which titles were released in 2020?
-- Filter all titles where the release_year column equals 2020.
-- Display the title, type and country of origin,
-- ordered alphabetically by title.
-- ------------------------------------------------------------
SELECT * FROM netflix;

SELECT
	title,
	release_year
FROM netflix
WHERE release_year = '2020';



-- ------------------------------------------------------------
-- #03 - Which are the top 10 directors with the most titles?
-- Group by the director field, count how many titles each one
-- directed and display the top 10. Make sure to exclude
-- records where director is null or empty.
-- ------------------------------------------------------------
SELECT * FROM netflix;

SELECT
	director,
	COUNT(*) as title_count
FROM netflix
WHERE director IS NOT NULL
GROUP BY director
ORDER BY title_count DESC
LIMIT 10;

 

-- ------------------------------------------------------------
-- #04 - What age ratings exist and how many titles does each have?
-- List all distinct values from the rating column and the
-- total number of titles for each one, ordered from most
-- frequent to least frequent.
-- ------------------------------------------------------------
 
SELECT * FROM netflix;

SELECT
	rating,
	COUNT (*) as title_count
FROM netflix
WHERE rating IS NOT NULL
GROUP BY rating
ORDER BY title_count DESC;
 
 
-- ------------------------------------------------------------
-- #05 - Search titles by keyword
-- Find all titles that contain the word "love"
-- (case-insensitive) in the title field.
-- Display the title, type and release year.
-- Hint: use ILIKE '%love%'
-- ------------------------------------------------------------

 SELECT 
 	title,
	type,
	release_year
 FROM netflix
 WHERE title ILIKE '%love%';
 
 
 
-- ============================================================
--  🟡 INTERMEDIATE — String functions, dates, subqueries
-- ============================================================
 
 
-- ------------------------------------------------------------
-- #06 - In which month of the year are most titles added?
-- The date_added field is stored as text (e.g. "September 25,
-- 2021"). Use TO_DATE to convert it, then use
-- EXTRACT(MONTH FROM ...) to find out which month has the
-- most additions to the catalog.
-- Hint: TO_DATE(date_added, 'Month DD, YYYY')
-- ------------------------------------------------------------

SELECT * FROM netflix;

SELECT
	EXTRACT(MONTH FROM TO_DATE(date_added, 'month DD, YYYY')) as date_added,
	COUNT (*) as title_count
FROM netflix
WHERE date_added IS NOT NULL
GROUP BY 1
ORDER BY title_count DESC;


-- ------------------------------------------------------------
-- #07 - Average movie duration by country
-- For movies (type = 'Movie'), the duration column contains
-- values like "90 min". Use SPLIT_PART(duration, ' ', 1) to
-- extract the number, cast it to integer with CAST, and
-- calculate the average duration grouped by country.
-- Show only countries with at least 5 movies.
-- ------------------------------------------------------------
 
SELECT * FROM netflix;


SELECT
    country,
    AVG(duration_int) AS duration_avg
FROM (
    SELECT
        country,
        CAST(SPLIT_PART(duration, ' ', 1) AS INTEGER) AS duration_int
    FROM netflix
    WHERE type = 'Movie'
        AND country IS NOT NULL
) AS subquery
GROUP BY country
HAVING COUNT(*) >= 5
ORDER BY duration_avg DESC;
 
 
 
-- ------------------------------------------------------------
-- #08 - Which countries have the greatest genre variety?
-- The listed_in field contains multiple genres separated by
-- comma (e.g. "Dramas, International Movies, Thrillers").
-- Use UNNEST(STRING_TO_ARRAY(listed_in, ', ')) to explode
-- genres into separate rows, then count how many distinct
-- genres each country has. List the top 10.
-- ------------------------------------------------------------
SELECT
	country,
	COUNT (*) as genre_count
FROM (
SELECT
    country,
    UNNEST(STRING_TO_ARRAY(listed_in, ', ')) AS genre
FROM netflix
WHERE country IS NOT NULL
) subquery
GROUP BY country
ORDER BY genre_count DESC
LIMIT 10;



 
 
 
-- ------------------------------------------------------------
-- #09 - Titles added in the last 30 days of the catalog
-- Find the most recent date_added in the dataset and list all titles added in the 30 days before it.
-- Use MAX in a subquery and filter with:
-- date >= max_date - INTERVAL '30 days'
-- ------------------------------------------------------------

SELECT * FROM netflix;
 
SELECT
	title,
	MAX(date_added, DATE >)
SELECT
	title,
	TO_DATE(date_added, 'month DD, YYYY') as date_added
FROM netflix;	
	
 
 
-- ------------------------------------------------------------
-- #10 - Country ranking by production over the years
-- Use a CTE to aggregate the total titles by country and
-- release_year. Then apply:
-- RANK() OVER (PARTITION BY release_year ORDER BY total DESC)
-- to rank countries within each year.
-- Show only the top 3 per year.
-- ------------------------------------------------------------
 

WITH production AS (
    SELECT
        country,
        release_year,
        COUNT(*) AS total
    FROM netflix
    WHERE country IS NOT NULL
    GROUP BY 1, 2
),
ranked AS (
    SELECT
        country,
        release_year,
        total,
        RANK() OVER (PARTITION BY release_year ORDER BY total DESC) AS rank
    FROM production
)
SELECT * FROM ranked
WHERE rank <= 3
ORDER BY release_year, rank;
 
