\# Instacart E-Commerce Quarterly Analytics Case Study (PostgreSQL)



\## Business Context

An open-ended PostgreSQL analytics case study analyzing quarter-over-quarter business performance (`Q2 Prior` vs. `Q3 Current`) across Instacart's 5-table relational dataset \*\*without explicit calendar dates\*\*, while auditing upstream data pipeline issues ahead of an engineering sync.



\---



\## Key Executive Findings



1\. \*\*Order Volume Rose, While Basket Size \& Retention Softened:\*\*

&#x20;  - \*\*Q2 (`prior`):\*\* `746` unique orders | `10,000` item rows | \*\*13.40\*\* avg. items/order | \*\*61.60%\*\* reorder rate

&#x20;  - \*\*Q3 (`curr`):\*\* `782` unique orders (\*\*+4.83%\*\*) | `10,000` item rows | \*\*12.79\*\* avg. items/order | \*\*58.16%\*\* reorder rate (\*\*-3.44 pp\*\*)

&#x20;  - \*Takeaway:\* Unique orders increased within the 10,000-row sample extracts, but both average basket size and repeat-purchase loyalty declined from Q2 to Q3.



2\. \*\*Department Share Shifts (Normalized for Sample-Size Bias):\*\*

&#x20;  - Because only `7,204` Q2 items and `1,825` Q3 items matched `ic\_products`, departments and aisles were compared using \*\*percentage share (`pct\_point\_diff` \& relative `pct\_change`)\*\* rather than raw counts.

&#x20;  - \*\*Share Gainers:\*\* `produce`, `dairy eggs`, `canned goods` (highest relative % gain: `alcohol`, `missing`, `bakery`).

&#x20;  - \*\*Share Decliners:\*\* `frozen`, `personal care`, `beverages` (steepest relative % drop: `personal care`, `pets`, `beverages`).



3\. \*\*Top Reordered SKUs (Preserving Unmapped `>10,000` Products via `LEFT JOIN`):\*\*

&#x20;  - \*\*Q2 Top 3:\*\* \*Chocolate Sandwich Cookies\* (`446`), \*All-Seasons Salt\* (`424`), \*Robust Golden Unsweetened Oolong Tea\* (`395`).

&#x20;  - \*\*Q3 Top 3:\*\* Unmapped SKU `#24852` (`96`), `#13176` (`82`), `#21137` (`76`) — preserved using `LEFT JOIN` instead of `INNER JOIN` so top-volume SKUs were not silently dropped.



\---



\## Data Pipeline \& Quality Issues Identified for Engineering



1\. \*\*Truncated Product Catalog (`ic\_products`):\*\* `COUNT(\*) = 10,000` and `MAX(product\_id) = 10,000`, leaving all `product\_id > 10,000` records unmapped (`NULL`) in `Q2` and `Q3` (reducing mapped coverage to `1,825` items in Q3 and hiding Q3's top 3 SKU names). \*Action: Backfill `>10,000` SKUs.\*

2\. \*\*Duplicate Lookup Keys (`ic\_aisles`):\*\* Duplicate `aisle\_id` records caused 2x row multiplication on joins until deduplicated (`SELECT DISTINCT`). \*Action: Enforce primary-key uniqueness on `ic\_aisles`.\*

3\. \*\*Corrupted Field Outlier (`ic\_order\_products\_prior`):\*\* `MAX(add\_to\_cart\_order) = 49,683` (compared to `54` in `curr`), indicating a likely column-shifted or corrupted ETL record. \*Action: Add range validation checks in ingestion.\*

4\. \*\*Extract Row Cap:\*\* Both order-product tables are capped at `10,000` rows each, requiring ratio/share normalization rather than raw volume comparisons.



\---



\## SQL Techniques Demonstrated

\- Multi-CTE pipelines (`WITH`), `LEFT JOIN`, `FULL OUTER JOIN`, and `UNION ALL`

\- Window functions (`SUM(...) OVER()`, `LAG()`, `ROW\_NUMBER() OVER(ORDER BY ...)`)

\- Defensive SQL: `COALESCE()`, `NULLS LAST`, float-safe percentage math (`100.0 \*`), and pre-join deduplication



\---



\## Files

\- `instacart\_case\_study.sql` — Full PostgreSQL queries, sanity checks, and business takeaways

\- Additional daily PostgreSQL interview drills (`SQLBolt` \& `DataLemur` Easy/Medium/Hard)

