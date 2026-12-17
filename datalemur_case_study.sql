-- ============================================================
-- Question 1: Macro Snapshot (Q2 Prior vs Q3 Current)
-- ============================================================
WITH quarterly_macros AS (
  SELECT 1 AS q_order, 'Q2_prior' AS quarter, COUNT(*) AS total_products_ordered, COUNT(DISTINCT order_id) AS total_unique_orders
  FROM ic_order_products_prior
  UNION ALL
  SELECT 2 AS q_order, 'Q3_curr' AS quarter, COUNT(*) AS total_products_ordered, COUNT(DISTINCT order_id) AS total_unique_orders
  FROM ic_order_products_curr
)

SELECT quarter, total_products_ordered, total_unique_orders,
ROUND((total_unique_orders - (LAG(total_unique_orders) OVER (ORDER BY q_order))) * 100.0 / (LAG(total_unique_orders) OVER (ORDER BY q_order)), 3) AS pct_change_prev_quarter
FROM quarterly_macros;
/*
RESULTS & INSIGHT:
- Q2 (Prior): 746 orders | 10,000 total items 
- Q3 (Curr):  782 orders | 10,000 total items
Takeaway: In Q3 we see an increase of 4.826 % in total unique orders. Also since the products are 10,000 in each quarter, the fact that there were 746 orders in Q2 and 782 orders in Q3 means that
the average cart size dropped from 13.4 to 12.79. This means that while we see an increase in the number of unique orders we also see the average size of the cart is decreasing.
*/

-- ============================================================
-- Question 2: Department Comparison (Q2 Prior vs Q3 Current)
-- ============================================================
WITH clean_aisles AS (
  SELECT DISTINCT aisle_id, aisle FROM ic_aisles
),
dep_aisle_prod_curr AS (
  SELECT curr.order_id, curr.product_id, p.product_name, d.department_id, d.department, a.aisle_id, a.aisle
  FROM ic_order_products_curr as curr
  INNER JOIN ic_products as p
    ON curr.product_id = p.product_id
  INNER JOIN ic_departments as d 
    ON p.department_id = d.department_id
  INNER JOIN clean_aisles as a 
    ON p.aisle_id = a.aisle_id
),
dep_aisle_prod_prior AS (
  SELECT prior.order_id, prior.product_id, p.product_name, d.department_id, d.department, a.aisle_id, a.aisle
  FROM ic_order_products_prior as prior
  INNER JOIN ic_products as p
    ON prior.product_id = p.product_id
  INNER JOIN ic_departments as d 
    ON p.department_id = d.department_id
  INNER JOIN clean_aisles as a 
    ON p.aisle_id = a.aisle_id
),
q2_dept AS (
  SELECT department, COUNT(product_id) AS prior_prod_count,
  ROUND(COUNT(product_id)* 100.0 / SUM(COUNT(product_id)) OVER(), 2) AS dpt_pct_prior
  FROM dep_aisle_prod_prior
  GROUP BY department
),
q3_dept AS (
  SELECT department, COUNT(product_id) AS curr_prod_count,
  ROUND(COUNT(product_id)* 100.0 / SUM(COUNT(product_id)) OVER(), 2) AS dpt_pct_curr
  FROM dep_aisle_prod_curr
  GROUP BY department
)

SELECT
  COALESCE(q2.department, q3.department) AS department, --using COALESCE() is important because of full outer join which could return NULL values.
  COALESCE(prior_prod_count, 0) AS prior_prod_count,
  COALESCE(dpt_pct_prior, 0) AS dpt_pct_prior,
  COALESCE(curr_prod_count, 0) AS curr_prod_count,
  COALESCE(dpt_pct_curr, 0) AS dpt_pct_curr,
  ROUND(COALESCE(dpt_pct_curr, 0) - COALESCE(dpt_pct_prior, 0), 2) AS pct_point_diff, --this column just returns the actual difference between the pcts over quarters, having it ensures that we don't show a misleading picture just by showing the pct_change
  ROUND((dpt_pct_curr - dpt_pct_prior) * 100.0 / dpt_pct_prior, 2) AS pct_change
FROM q2_dept AS q2
FULL OUTER JOIN q3_dept AS q3
  ON q2.department = q3.department
ORDER BY pct_change DESC NULLS LAST;

/*
RESULTS & INSIGHT:
- Top gaining departments (most relative gain): alcohol, missing, bakery
- Top gaining departments (most increase in department share): produce, dairy eggs, canned goods
- Top declining departments (most relative decline): personal care, pets, beverages
- Top declining departments (most decrease in department share): frozen, personal care, beverages

Notes:
- Only product_id <= 10,000 matched ic_products (7,204 items in Q2 vs 1,825 in Q3), so I compared % share instead of raw counts to remove sample-size bias.
- The ic_aisle table has duplicate entries.
Recommended Engineering Actions: backfill >10,000 SKUs in ic_products (causing Q3's 1,825-row drop) and deduplicate ic_aisles.