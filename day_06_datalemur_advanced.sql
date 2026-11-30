--SQL Ranking Window Functions
/*In SQL, ranking functions help us assign ranks to rows based on partitioning and order expressions.
 Think of these ranks as numbers that indicate the position of a row within a specific "window" of data.*/
--Syntax:
SELECT 
  RANK() / DENSE_RANK() / ROW_NUMBER() OVER ( -- Compulsory expression
    PARTITION BY partitioning_expression -- Optional expression
    ORDER BY order_expression) -- Compulsory expression
FROM table_name;

/* RANK() vs DENSE_RANK() vs ROW_NUMBER:
ROW_NUMBER(): This function assigns a unique sequential number to each row within a window. It's like numbering the rows in order.
RANK(): The RANK() function handles tied values by assigning the same rank to them. However, it may skip subsequent ranks, leaving gaps in the sequence.
DENSE_RANK(): Similar to RANK(), DENSE_RANK() also handles tied values by assigning the same rank. However, it does not skip ranks, resulting in no gaps in the sequence*/

/*Task1 (Medium): Assume there are three Spotify tables: artists, songs, and global_song_rank, which contain information about the artists, songs, and music charts, respectively.
Write a query to find the top 5 artists whose songs appear most frequently in the Top 10 of the global_song_rank table.
Display the top 5 artist names in ascending order, along with their song appearance ranking.
If two or more artists have the same number of song appearances, they should be assigned the same ranking, and the rank numbers should be continuous (i.e. 1, 2, 2, 3, 4, 5)*/
--Solution:
WITH artists_top_10 AS (
SELECT artist_name,
DENSE_RANK() OVER(ORDER BY COUNT(name) DESC) AS artist_rank
FROM artists
JOIN songs ON artists.artist_id = songs.artist_id
JOIN global_song_rank AS ranking ON songs.song_id = ranking.song_id
WHERE rank <= 10
GROUP BY artists.artist_name
)
SELECT artist_name, artist_rank
FROM artists_top_10
WHERE artist_rank <= 5;

--Incorrect Solution: 
WITH artists_top_10 AS (
SELECT DISTINCT artist_name, COUNT(name) OVER(PARTITION BY artist_name) AS global_songs_count --instead of partitioning the window by artist_name and using DISTINCT to remove duplicates, i should've just used GROUP BY.
FROM artists
JOIN songs ON artists.artist_id = songs.artist_id
JOIN global_song_rank AS ranking ON songs.song_id = ranking.song_id
WHERE rank <= 10
)
SELECT artist_name,
DENSE_RANK() OVER(ORDER BY global_songs_count DESC) AS artist_rank
FROM artists_top_10
ORDER BY artist_rank LIMIT 7; --hardcoding this is bad because if the dataset is changed then i have to change the code again, instead i should write the code dynamically like the correct solution.