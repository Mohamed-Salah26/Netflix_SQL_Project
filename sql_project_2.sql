select * 
from netflix_titles;

select count(*)
from netflix_titles;

select distinct type
from netflix_titles;

/*
15 Business Problems & Solutions

1. Count the number of Movies vs TV Shows
2. Find the most common rating for movies and TV shows
3. List all movies released in a specific year (e.g., 2020)
4. Find the top 5 countries with the most content on Netflix
5. Identify the longest movie
6. Find content added in the last 5 years
7. Find all the movies/TV shows by director 'Rajiv Chilaka'!
8. List all TV shows with more than 5 seasons
9. Count the number of content items in each genre
10.Find each year and the average numbers of content release in India on netflix. 
return top 5 year with highest avg content release!
11. List all movies that are documentaries
12. Find all content without a director
13. Find how many movies actor 'Salman Khan' appeared in last 10 years!
14. Find the top 10 actors who have appeared in the highest number of movies produced in India.
15.
Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
the description field. Label content containing these keywords as 'Bad' and all other 
content as 'Good'. Count how many items fall into each category.
*/


-- 1/ Count the number of Movies vs TV Shows
select type, count(distinct show_id)
from netflix_titles
group by type;


-- 2/ Find the most common rating for movies and TV shows
with common_ratings 
AS (
select type, rating, count(*) counting,
rank() over(partition by type order by count(*) DESC) AS rnk
from netflix_titles
group by type, rating
)
select type, rating, counting
from common_ratings
where rnk = 1;


-- 3. List all movies released in a specific year (e.g., 2020)
select * 
from netflix_titles
where release_year = 2020;


-- 4. Find the top 5 countries with the most content on Netflix

select TRIM(substring_index(substring_index(country,',',n), ',',-1)) AS single_country,
COUNT(*) AS total_content
FROM netflix_titles
JOIN (
    SELECT 1 AS n UNION SELECT 2 UNION SELECT 3
    UNION SELECT 4 UNION SELECT 5
) numbers ON n <= 1 + LENGTH(country) - LENGTH(REPLACE(country, ',', ''))
WHERE country IS NOT NULL
GROUP BY single_country
ORDER BY total_content DESC
LIMIT 5; 


-- 5. Identify the longest movie
select title, duration
from netflix_titles
where type = 'Movie'
AND duration IS NOT NULL
order by CAST(substring_index(duration, ' ', 1) AS UNSIGNED) DESC 
limit 1;


-- 6. Find content added in the last 5 years
select title, date_added
from netflix_titles
where date_added >= now() - interval 5 year;


-- 7. Find all the movies/TV shows by director 'Roman Polański'!
select * 
from netflix_titles
where director = 'Roman Polański';


-- 8. List all TV shows with more than 5 seasons
select * 
from netflix_titles
where type = 'TV Show'
AND CAST(duration AS UNSIGNED) > 5;


-- 9. Count the number of content items in each genre
select rating, count(*)
from netflix_titles
where rating is not NULL
AND rating not like '% min'
group by rating
order by 2 DESC;


-- 10.Find each year and the average numbers of content release in United State on netflix.
   -- return top 5 year with highest avg content release !
select release_year, 
count(*) AS year_content_count,
ROUND(count(*)/ (select count(*) from netflix_titles where country like '%United States%') *100 ,2) AS avg_release_share
from netflix_titles
where country like '%United States%'
group by release_year
order by year_content_count DESC
limit 5;


-- 11. List all movies that are documentaries
select *
from netflix_titles
where type = 'Movie'
AND listed_in like '%Documentaries%';


-- 12. Find all content without a director
select *
from netflix_titles
where director is NULL;


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!
select *
from netflix_titles
where date_added >= now() - interval 10 year
AND `cast` like '%Salman Khan%';


-- 14. Find the top 10 actors who have appeared in movies produced in United states

select TRIM(substring_index(substring_index(`cast`,',',n), ',',-1)) AS single_cast,
COUNT(*) AS total_contribution
FROM netflix_titles
JOIN (
    SELECT 1 AS n UNION SELECT 2 UNION SELECT 3
    UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9 UNION SELECT 10 UNION SELECT 11 UNION SELECT 12
) numbers ON n <= 1 + LENGTH(`cast`) - LENGTH(REPLACE(`cast`, ',', ''))
WHERE `cast` IS NOT NULL
AND country = 'United States'
GROUP BY single_cast
order by 2 DESC
limit 10;


-- 15. Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
-- the description field. Label content containing these keywords as 'Bad' and all other 
-- content as 'Good'. Count how many items fall into each category.

WITH new_table AS
(
select *,
CASE
	WHEN `description` like '%kill%' OR 
    `description`like '%violence%' THEN 'Violence Content'
	ELSE 'Good Content'
END AS Category
from netflix_titles)

select Category, count(*) 
from new_table
group by Category


-- END of Project