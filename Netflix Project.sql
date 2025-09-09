/* Netflix Data Analysis

This repository contains a set of SQL queries used for a data analysis project on Netflix content. The queries are designed to solve various business problems and provide insights into the Netflix dataset. */

DROP TABLE IF EXISTS netflix;

CREATE TABLE netflix
(
    show_id VARCHAR(100),
    type VARCHAR(10),
    title VARCHAR(150),
    director VARCHAR(250),
    casts VARCHAR(1000),
    country VARCHAR(150),
    date_added VARCHAR(50),
    release_year INT,
    rating VARCHAR(20),
    duration VARCHAR(15),
    listed_in VARCHAR(100),
    description VARCHAR(250)
);

-- Initial Data Exploration

-- View all data
SELECT * FROM netflix;

-- Count total content
SELECT
    COUNT(*) AS total_content
FROM netflix;

-- Get distinct content types
SELECT
    DISTINCT type
FROM netflix;

-- 1. Count the Number of Movies vs. TV Shows

SELECT
    type,
    COUNT(*) AS total_content
FROM netflix
GROUP BY 1;

-- 2. Find the Most Common Rating for Movies and TV Shows

SELECT
    type,
    rating
FROM
(
    SELECT
        type,
        rating,
        COUNT(*),
        RANK() OVER(PARTITION BY type ORDER BY COUNT(*) DESC) AS ranking
    FROM netflix
    GROUP BY 1, 2
) AS t1
WHERE
    ranking = 1;

-- 3. List All Movies Released in a Specific Year (e.g., 2018)

SELECT
    title,
    release_year
FROM netflix
WHERE
    release_year = 2018 AND type = 'Movie';

-- 4. Find the Top 5 Countries with the Most Content on Netflix

SELECT
    TRIM(UNNEST(STRING_TO_ARRAY(country, ','))) AS new_country,
    COUNT(show_id) AS total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

-- 5. Identify the Longest Movie

SELECT
    title,
    duration
FROM netflix
WHERE
    type = 'Movie'
ORDER BY
    SPLIT_PART(duration, ' ', 1)::INT DESC
LIMIT 1;

-- 6. Find Content Added in the Last 5 Years

SELECT *
FROM netflix
WHERE
    To_Date(date_added, 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '5 years';

-- 7. Find All Movies/TV Shows by Director 'Steven Spielberg'

SELECT *
FROM netflix
WHERE
    director ILIKE '%Steven Spielberg%'

-- 8. List All TV Shows with More Than 5 Seasons

SELECT *
FROM netflix
WHERE
    type = 'TV Show'
    AND
    SPLIT_PART(duration, ' ', 1)::INT > 5;

-- 9. Count the Number of Content Items in Each Genre

SELECT
    TRIM(UNNEST(STRING_TO_ARRAY(listed_in, ','))) AS genre,
    COUNT(show_id) AS total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC;

-- 10. Find each year's content release count in Canada

SELECT
    EXTRACT(YEAR FROM To_Date(date_added, 'Month DD, YYYY')) AS year,
    COUNT(*) AS yearly_content_count
FROM netflix
WHERE
    country ILIKE '%Canada%'
GROUP BY 1
ORDER BY 1;

-- 11. List All Movies that are Documentaries

SELECT *
FROM netflix
WHERE
    type = 'Movie'
    AND
    listed_in ILIKE '%Documentaries%';

-- 12. Find All Content Without a Director

SELECT *
FROM netflix
WHERE
    director IS NULL;

-- 13. Find How Many Movies Actor 'Marie Kondo' Appeared in the Last 10 Years

SELECT *
FROM netflix
WHERE
    casts ILIKE '%Marie Kondo%'
    AND
    release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10;

-- 14. Find the Top 10 Actors Who Have Appeared in the Highest Number of Movies Produced in Canada

SELECT
    TRIM(UNNEST(STRING_TO_ARRAY(casts, ','))) AS actor,
    COUNT(*) AS total_content
FROM netflix
WHERE
    country ILIKE '%Canada%'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;

-- 15. Categorize Content Based on 'Kill' and 'Violence' Keywords

SELECT
    category,
    COUNT(*) AS content_count
FROM (
    SELECT
        CASE
            WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix
) AS categorized_content
GROUP BY category;