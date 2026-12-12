/* Task1 (medium): Assume you're given a table on Walmart user transactions. Based on their most recent transaction date, write a query that retrieve the users along with the number of products they bought.
Output the user's most recent transaction date, user ID, and the number of products, sorted in chronological order by the transaction date.*/
--Solution:
WITH latest_transactions AS (
SELECT user_id,
transaction_date,
DENSE_RANK() OVER(PARTITION BY user_id ORDER BY transaction_date DESC)
FROM user_transactions)

SELECT MAX(transaction_date) AS transaction_date, user_id, COUNT(user_id) AS purchase_count FROM latest_transactions
WHERE dense_rank = 1
GROUP BY user_id
ORDER BY transaction_date;

/*Task2 (medium): Assume you're given a table with measurement values obtained from a Google sensor over multiple days with measurements taken multiple times within each day.
Write a query to calculate the sum of odd-numbered and even-numbered measurements separately for a particular day and display the results in two different columns.*/
--Solution:
WITH numbered_table AS (
SELECT *, CAST(measurement_time AS DATE) AS measurement_day, ROW_NUMBER() OVER(PARTITION BY (CAST(measurement_time AS DATE)) ORDER BY measurement_time) FROM measurements)

SELECT measurement_day, SUM(CASE
WHEN (row_number % 2 != 0) THEN measurement_value
ELSE 0
END) AS odd_sum,
SUM(CASE 
WHEN (row_number % 2 = 0) THEN measurement_value
ELSE 0
END) AS even_sum
FROM numbered_table
GROUP BY measurement_day;

/* LEAD() and LAG()
LEAD() and LAG() are time-series window functions used to access data from rows that come after, or before the current row within a result set based on a specific column order.

Syntax:
LEAD(column_name, offset) OVER (  -- Compulsory expression
  PARTITION BY partition_column -- Optional expression
  ORDER BY order_column) -- Compulsory expression
  
LAG(column_name, offset) OVER ( -- Compulsory expression
  PARTITION BY partition_column -- Optional expression
  ORDER BY order_column) -- Compulsory expression

REAL LIFE SCENARIOS
Retail Management: Forecasting Sales
Scenario: Forecast inventory requirements by analyzing upcoming sales trends in order to adjust stock levels accordingly.

Example Query:

SELECT
  sales_date,
  product_id,
  sales_quantity,
  LEAD(sales_quantity) OVER (ORDER BY sales_date) AS next_day_sales
FROM sales_data;
Results:

sales_date	product_id	sales_quantity	next_day_sales
2023-08-01	A001	100	75
2023-08-02	A001	75	50
2023-08-03	A001	50	60
2023-08-04	A001	60	80
2023-08-05	A001	80	70
*/

/*Task3 (hard): The Bloomberg terminal is the go-to resource for financial professionals, offering convenient access to a wide array of financial datasets.
 In this SQL interview query for Data Analyst at Bloomberg, you're given the historical data on Google's stock performance.
Your task is to:
-Calculate the difference in closing prices between consecutive months.
-Calculate the difference between the closing price of the current month and the closing price from 3 months prior.*/
--Solution:
with monthly_prices as (
  select date_trunc('month', date) as year_month, avg(close) as monthly_close from stock_prices
  where ticker = 'GOOG'
  group by year_month
  )
select year_month, monthly_close,
monthly_close - lag(monthly_close) over(order by year_month) as consecutive_difference,
monthly_close - lag(monthly_close, 3) over(order by year_month) as three_month_difference
from monthly_prices
order by year_month;

/*Task2 (hard): Assume you're given a table containing information about Wayfair user transactions for different products.
 Write a query to calculate the year-on-year growth rate for the total spend of each product, grouping the results by product ID.
The output should include the year in ascending order, product ID, current year's spend, previous year's spend and year-on-year growth percentage, rounded to 2 decimal places.*/
--Solution:
SELECT EXTRACT(YEAR FROM transaction_date) AS year, product_id, spend as curr_year_spend,
LAG(spend) OVER (PARTITION BY product_id ORDER BY transaction_date) AS prev_year_spend,
ROUND((spend - LAG(spend) OVER (PARTITION BY product_id ORDER BY transaction_date)) / (LAG(spend) OVER (PARTITION BY product_id ORDER BY transaction_date)) * 100, 2) AS yoy_rate
FROM user_transactions;