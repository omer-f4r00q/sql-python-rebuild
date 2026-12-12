--Self Join, Union, Intersect and Except

--1. SELF JOIN
/*Imagine you're part of the Goodreads Books team and you're designing a book recommendation system that provides users with personalized book suggestions tailored to their preferences.
 In other words, if someone loves romance, you want to give them more romantic options!

Finding Similar Books Within the Same Genre
Here's the query that generates meaningful book recommendations:

SELECT
  b1.genre,
  b1.book_title AS current_book,
  b2.book_title AS suggested_book
FROM goodreads AS b1
INNER JOIN goodreads AS b2
  ON b1.genre = b2.genre
WHERE b1.book_id != b2.book_id
ORDER BY b1.book_title;
Here's the breakdown:

We're using a self-join on the genre column to find books of the same genre.
The WHERE clause ensures that we don't suggest the same book as itself.
The result will show their genres, the book they're reading, and the suggested book from the same genre.*/

/*Task1 (easy): As a HR Analyst, you're asked to identify all employees who earn more than their direct managers. The result should include the employee's ID and name.*/
--Solution:
select emp.employee_id, emp.name as employee_name from employee as emp
inner join employee as mgr
on emp.manager_id = mgr.employee_id
where emp.salary > mgr.salary;

--2. UNION and UNION ALL
/*In this lesson, we'll think about joining tables VERTICALLY using UNION, instead of HORIZONTALLY using joins.
In SQL, UNION and UNION ALL and are operators used to vertically concatenate two or more results.

The key difference between UNION ALL and UNION is:
-UNION ALL keeps everything, including duplicates.
-UNION removes duplicates, so you get only the unique items.

To ensure the correct use of UNION ALL and UNION, remember to follow these rules:
-The number of columns in each SELECT statement must match.
-The data types (e.g. INT, VARCHAR, DATETIME, etc.) of the columns must match.
-The columns selected in both SELECT statements must be in the same order.*/

/*Task1 (Very hard): Amazon wants to maximize the storage capacity of its 500,000 square-foot warehouse by prioritizing a specific batch of prime items.
The specific prime product batch detailed in the inventory table must be maintained.
So, if the prime product batch specified in the item_category column included 1 laptop and 1 side table, that would be the base batch.
 We could not add another laptop without also adding a side table; they come all together as a batch set.
After prioritizing the maximum number of prime batches, any remaining square footage will be utilized to stock non-prime batches, which also come in batch sets and cannot be separated into individual items.
Write a query to find the maximum number of prime and non-prime batches that can be stored in the 500,000 square feet warehouse based on the following criteria:
Prioritize stocking prime batches
After accommodating prime items, allocate any remaining space to non-prime batches
Output the item_type with prime_eligible first followed by not_prime, along with the maximum number of batches that can be stocked.

Assumptions:
-Again, products must be stocked in batches, so we want to find the largest available quantity of prime batches, and then the largest available quantity of non-prime batches
-Non-prime items must always be available in stock to meet customer demand, so the non-prime item count should never be zero.
-Item count should be whole numbers (integers).*/

--Solution (had to get a few hints):
with summary as (
    select item_type, count(item_id) as batch_size, sum(square_footage) as batch_space
    from inventory
    group by item_type
),
prime_summary as (
    select floor(500000/batch_space) as total_prime_batches,
    floor(500000/batch_space) * batch_space as total_prime_area,
    item_type,
    batch_size
    from summary
    where item_type = 'prime_eligible'
),
non_summary as (
    select floor((500000 - (select total_prime_area from prime_summary))/batch_space) as total_non_batches,
    item_type,
    batch_size
    from summary
    where item_type = 'not_prime'
)

select item_type, total_prime_batches * batch_size as item_count from prime_summary
union all
select item_type, total_non_batches * batch_size as item_count from non_summary;