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