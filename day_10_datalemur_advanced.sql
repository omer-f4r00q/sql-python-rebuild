--SQL Pivoting and Unpivoting
/*
- Pivoting involves rotating a table by converting unique values from a single column into multiple columns.
- This rearrangement turns rows into column values, often involving aggregations on remaining columns.
- On the other hand, unpivoting reverses this operation by transforming columns into row values.

Example: With 4 social media platforms (Instagram, Twitter, TikTok, and YouTube), we'll pivot these platforms from rows into columns using the CASE statement along with the MAX() aggregate function.*/
SELECT
  superhero_alias,
  MAX(CASE WHEN platform = 'Instagram' THEN engagement_rate END) AS instagram_engagement_rate,
  MAX(CASE WHEN platform = 'Twitter' THEN engagement_rate END) AS twitter_engagement_rate,
  MAX(CASE WHEN platform = 'TikTok' THEN engagement_rate END) AS tiktok_engagement_rate,
  MAX(CASE WHEN platform = 'YouTube' THEN engagement_rate END) AS youtube_engagement_rate
FROM marvel_avengers
WHERE superhero_alias IN ('Iron Man', 'Captain America', 'Black Widow', 'Thor')
GROUP BY superhero_alias
ORDER BY superhero_alias;

--For unpivoting, we use SELECT statment for each column and then use UNION ALL:
SELECT superhero_alias, 'Instagram' AS platform, instagram_rate AS engagement_rate FROM wide_table
UNION ALL
SELECT superhero_alias, 'Twitter' AS platform, twitter_rate AS engagement_rate FROM wide_table
UNION ALL
SELECT superhero_alias, 'YouTube' AS platform, youtube_rate AS engagement_rate FROM wide_table;

--SQL String Functions:
/*String-text functions are incredibly useful for cleaning your data. These functions will help you manipulate and transform text-based data effortlessly.
We use the following functions:
- Tidying up data with UPPER() and LOWER(): The UPPER() function capitalizes every letter in a string, while the LOWER() function does the opposite.
    Syntax: LOWER(string)
- Extracting substrings with LEFT() and RIGHT(): The LEFT() function extracts you the initial n characters from a string, while the RIGHT() function retrieves the last n characters.
    Syntax: LEFT(string, n)
- Calculating length with LENGTH(): The LENGTH() function simply returns the length of a string, including the empty space in between.
    Syntax: LENGTH(string)
- Determining position with POSITION(): The POSITION() function is used to determine the starting position of a substring within a larger string.
  It returns the position (index) of the first occurrence of a substring within the specified string.
    Syntax: POSITION(substring IN string)
- Removing spaces using TRIM(), LTRIM(), RTRIM(), and BTRIM(): 
    The TRIM() function removes spaces from both ends of a string. Additionally, we have three more functions to handle trimming from specific sides:
    LTRIM() removes spaces (or specified characters) from the beginning of a string.
    RTRIM() removes spaces (or specified characters) from the end of a string.
    BTRIM() removes specified characters from both the beginning and the end of a string.
        Example:
        SELECT 
        TRIM('     Spiderman') AS full_trim,
        LTRIM('Iron Man', 'Iron ') AS left_trim,
        RTRIM('Scarlet Witch', ' Witch') AS right_trim,
        BTRIM('   Falcon   ', ' ') AS combination_trim1,
        BTRIM('...Iron Man...', '.') AS combination_trim2
        FROM marvel_avengers;
        Output:
        full_trim	left_trim	right_trim	combination_trim1	combination_trim2
        Spiderman	Man	        Scarlet	    Falcon	            Iron Man
- Concatenating strings with CONCAT(): The CONCAT() function combines two or more strings into one.
    Syntax: CONCAT('string1', 'string2', 'stringn')
- Concatenating strings with separators using CONCAT_WS(): CONCAT_WS() function concatenates multiple strings into a single string with a specified separator between each string.
  "CONCAT_WS" stands for "Concatenate With Separator".
    Syntax: CONCAT_WS(separator, string1, string2, ...)
- Slicing and dicing strings using SUBSTRING(): The SUBSTRING() function returns a portion of a string based on the specified starting position and length.
  With a negative index, SUBSTRING() counts characters from the end of the string, offering a different perspective compared to counting from the beginning.
    Syntax: SUBSTRING(string, start_position [mandatory], length [optional])
    *Note: never use SUBSTRING() with -ve numbers as start position in PostgreSQL, use it only in MySQL
- Extracting substring based on delimiter using SPLIT_PART(): The SPLIT_PART() function enables you to extract specific segments of a string based on a delimiter.
  This function is particularly useful when dealing with strings containing structured data separated by a common pattern.
    Syntax: SPLIT_PART(string, delimiter, part_number) *we can use -ve numbers in 'part_number'
*/

/*Task1 (Easy): Assume you're given the customer table containing all customer details.
The branch manager is looking for a male customer whose name ends with "son" and he's 20 years old.
Solution:*/
SELECT customer_id, customer_name, gender, age, zip_code, city, state from customers
WHERE LOWER(customer_name) LIKE '%son' AND age = 20; 

/*Task2 (Easy): CVS Health wants to gain a clearer understanding of its pharmacy sales and the performance of various products.
Write a query to calculate the total drug sales for each manufacturer. Round the answer to the nearest million and report your results in descending order of total sales.
In case of any duplicates, sort them alphabetically by the manufacturer name.
Since this data will be displayed on a dashboard viewed by business stakeholders, please format your results as follows: "$36 million".
Solution:*/
SELECT manufacturer, CONCAT('$', LEFT((ROUND(SUM(total_sales), -6) :: TEXT), LENGTH((ROUND(SUM(total_sales), -6) :: TEXT)) - 6), ' million') AS sales_mil FROM pharmacy_sales
GROUP BY manufacturer
ORDER BY ROUND(SUM(total_sales), -6) DESC, manufacturer;