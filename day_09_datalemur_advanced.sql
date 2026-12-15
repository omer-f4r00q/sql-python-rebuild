/*INTERSECT in SQL
example: List 1: 2, 4, 6, 8, 10 List 2: 4, 5, 8, 10, 15
When you use INTERSECT operator on these two lists, it gives you the numbers that are in both lists, which in this case would be 4, 8, and 10.
It removes duplicates, so you get a clean list of common elements between two different tables.*/
--Syntax:
SELECT ingredient
FROM recipe_1
INTERSECT
SELECT ingredient
FROM recipe_2;

/*Suppose you want to identify and retrieve order IDs that represent orders with two or more books that have been successfully delivered.
Solution*/
select o.order_id from orders as o
where quantity >= 2
intersect 
select d.order_id from deliveries as d 
where delivery_status = 'Delivered';

/*EXCEPT in SQL
The SQL EXCEPT statement is like a filter that helps you find records that are unique to one set of data when you have two sets of data.
Example:
Here are the recipes for your reference: Recipe 1 (6 items): Flour, Sugar, Eggs, Milk, Vanilla Extract, Salt Recipe 2 (6 items): Flour, Sugar, Eggs, Cinnamon, Nutmeg, Salt
--Syntax*/
SELECT ingredient
FROM recipe_1
EXCEPT
SELECT ingredient
FROM recipe_2;

/*Conditions for UNION, UNION ALL, INTERSECT, EXCEPT:
-The number of columns and their order in the SELECT statements must match between the tables.
-The data types of corresponding columns in both tables should either be the same or compatible.*/

/*Task1 (easy): Write a query to return the IDs of the Facebook pages that have zero likes. The output should be sorted in ascending order based on the page IDs.
Solution*/
select p.page_id from pages as p
except
select pl.page_id from page_likes as pl
order by page_id;

/*Best Practices to Write Clean SQL Queries With Examples
    8 SQL query best practices:
        -Uppercase for Keywords
        -Lowercase or Snake Case for Names
        -Descriptive and Concise Aliases
        -Consistent Formatting and Indentation
        -Avoid Writing SELECT *
        -Use JOINs Explicitly for Clarity
        -Format Dates Consistently
        -Comment Wisely
*/

/* SQL Order of Execution
Why should you know this?
1. Accurate and relevant results
2. Query optimization
3. Efficient resource utilization
4. Reduced query complexity

Order of Execution:
1. FROM
2. WHERE
3. GROUP BY
4. HAVING
5. SELECT
6. ORDER BY
7. LIMIT/OFFSET

Example:*/
SELECT 
  product_category, 
  AVG(price) AS avg_price
FROM products
WHERE stock_quantity > 0
GROUP BY product_category
HAVING AVG(price) > 50
ORDER BY avg_price DESC
LIMIT 5;
/*
-Retrieve data from the products table.
-Apply the filter condition in the WHERE clause to the data.
-Group the filtered data by the product_category column and calculate the average price for each group.
-Filter the grouped data using the HAVING clause condition.
-Select the product_category column and the calculated average price for the final result set.
-Sort the result set based on the calculated average price in descending order.
-Limit the result set to a maximum of 5 rows.
*/