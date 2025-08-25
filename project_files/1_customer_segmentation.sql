WITH customer_ltv AS (
	SELECT
		customerkey,
		customer_name,
		SUM(total_net_revenue) AS total_ltv
	FROM cohort_analysis
	GROUP BY
		customerkey,
		customer_name
	ORDER BY
		customerkey
), percentile_ltv AS (
SELECT
	PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_Ltv) AS percentile_25th,
	PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_ltv) AS percentile_75th
FROM customer_ltv
), customer_segmentation AS (
SELECT
	customerkey,
	customer_name,
	total_ltv,
	CASE
		WHEN total_ltv < percentile_25th THEN '1-LOW-VALUE'
		WHEN total_ltv BETWEEN percentile_25th AND percentile_75th THEN '2-MID-VALUE'
		ELSE '3-HIGH-VALUE'
	END AS customer_value
	
FROM customer_ltv, percentile_ltv
)
SELECT
	customer_value,
	COUNT(customerkey) AS customer_count,
	SUM(total_ltv) AS total_customer_ltv,
	AVG(total_ltv) AS avg_customer_ltv,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_ltv) AS median_customer_ltv
FROM customer_segmentation
GROUP BY
	customer_value
ORDER BY
	customer_value