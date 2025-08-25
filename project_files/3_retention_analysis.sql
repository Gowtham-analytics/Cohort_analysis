WITH last_order_date AS (
	SELECT
		MAX(orderdate) AS global_last_purchase_date
	FROM cohort_analysis
),
customer_purchase_info AS (
SELECT
	customerkey,
	customer_name,
	first_purchase_year AS first_purchase_date,
	MAX(orderdate) AS last_purchase_date
FROM cohort_analysis
GROUP BY
	customerkey,
	customer_name,
	first_purchase_year
),
churned_check AS (
SELECT
	c.*,
	CASE
		WHEN first_purchase_date = last_purchase_date AND c.last_purchase_date > l.global_last_purchase_date - INTERVAL '6 months' THEN 'New'
		WHEN c.last_purchase_date > l.global_last_purchase_date - INTERVAL '6 months' THEN 'Active'
		ELSE 'Churned'
	END	AS customer_status
FROM customer_purchase_info c, last_order_date l
)

SELECT
	customerkey,
	customer_name,
	first_purchase_date,
	last_purchase_date,
	customer_status
FROM churned_check
ORDER BY
	customerkey