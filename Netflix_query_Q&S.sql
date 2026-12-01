-- Netflix Project
DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix(
	show_id VARCHAR(10),
	type VARCHAR(25),
	title VARCHAR(150),
	director VARCHAR(250),
	casts VARCHAR(1000),
	country VARCHAR(150),
	date_added VARCHAR(50),
	release_year INT,
	rating VARCHAR(10),
	duration VARCHAR(15),
	listed_in VARCHAR(100),
	description VARCHAR(300)
);

SELECT *
FROM netflix;

SELECT
	COUNT(*) AS total_content
FROM netflix;

SELECT 
	DISTINCT type
FROM netflix;

SELECT 
	DISTINCT director
FROM netflix
WHERE director IS NOT NULL
AND director != ' ';

-- 15 Business Problems
1. Count the number of Movies vs TV shows

SELECT 
	type,
	COUNT(*) AS total_count
FROM netflix
GROUP BY type;

2. Find the most common rating for movies and TV shows
WITH rank_level AS
(
SELECT
	type,
	rating,
	COUNT(*),
	RANK() OVER(PARTITION BY type ORDER BY COUNT(*) DESC) AS ranking
	--MAX(rating)
FROM netflix
GROUP BY 1,2
ORDER BY 1, 3 DESC
)
SELECT 
	type,
	rating AS common_rating
FROM rank_level
WHERE ranking = 1;

3. List all movies released in a specific year (e.g., 2020)
filter 2020
movies

SELECT *
FROM netflix
WHERE type = 'Movie' A
ND release_year = 2020;

4 Find the top 5 countries with the most content on Netflix
 SELECT 
 	 UNNEST(STRING_TO_ARRAY(country, ',')) AS new_country,
	 COUNT(show_id) AS total_content
 FROM netflix
 GROUP BY 1
 ORDER BY 2 DESC
 LIMIT 5;

/*SELECT 
UNNEST(STRING_TO_ARRAY(country, ',')) AS new_country
FROM netflix;*/

5. Identify the longest movie

SELECT *
FROM netflix
WHERE 
	type = 'Movie'
	AND duration = (
					SELECT MAX(duration)
					FROM netflix);

6. Find content added in the last 6 years
SELECT 
	*
FROM netflix
WHERE 
	TO_DATE(date_added, 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '6 years'
;

. Find all the movies/TV shows by director 'Rajiv Chilaka'!
SELECT
	*
FROM netflix
WHERE director ILIKE '%Rajiv Chilaka%';


8. List all TV shows with more than 5 seasons
SELECT 
	*
FROM netflix
WHERE 
type = 'TV Show' AND
SPLIT_PART(duration, ' ', 1)::numeric > 5 ;

 9 Count the number of content items in each genre

SELECT 
	UNNEST(STRING_TO_ARRAY(listed_in,',')) AS genre,
	COUNT(show_id)
FROM netflix
GROUP BY 1;

10. Find each year and the average numbers of content release by India on netflix
 return top 5 year with highest avg content release!
SELECT 
	EXTRACT(YEAR FROM TO_DATE(date_added, 'Month DD, YYYY')) AS year,
	COUNT(*) AS yearly_content,
	ROUND(COUNT(*)::numeric/(SELECT COUNT(*) FROM netflix WHERE country = 'India')::numeric*100,2) As avg_content_year
	
FROM netflix
WHERE country = 'India'
GROUP BY 1;


11. List all movies that are documentaries

SELECT *
FROM netflix
WHERE listed_in ILIKE '%documentaries%';

12. Find all content without a director
SELECT *
FROM netflix
WHERE director IS NULL;

13. Find how many movies actor 'Salman Khan' appeared in last 15 years!

SELECT *
FROM netflix
WHERE casts ILIKE '%Salman Khan%'
AND release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 15;

14. Find the top 10 actors who have appeared in the highest number of movies produced in India.

SELECT 
-- show_id,
-- casts,
UNNEST(STRING_TO_ARRAY(casts,',')) AS actors,
COUNT(*) AS total_content
FROM netflix
WHERE country ILIKE '%India%'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10
;

15. Categorize the content based on the presence of the keywords 'kill' and 'violence' 
in the description field. Label content containing these keywords as 'Bad' and all other content
as 'Good'. Count how many items fall into each category.

WITH new_table
AS
(
SELECT 
	*,
	CASE
		WHEN description ILIKE '%kill%' OR 
			description ILIKE '%violence%' THEN 'Bad Content'
		ELSE 'Good Content'
	END AS category
FROM netflix
)
SELECT
	category,
	COUNT(*) AS total_content
FROM new_table
GROUP BY 1
;
