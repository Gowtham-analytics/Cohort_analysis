# Cohort and Retention analysis

## 📌 Project overview

This project explores Customer behaviour and revenue patterns using cohort analysis

#### - Analytics and visuals:

- 👤 Customer segmentaion count
- 💵 Cutomer Total and median life time value
- 📈 Acquisition revenue trend
- 🔢 Customer count by year
- 💴 Customer revenue retention
- 🏷️ Customer status analysis

## 📊 Project preview

![customer_segmentation](pngs/customer_segmentation.png)

![cohort_analysis](pngs/cohort_analysis.png)

![customer_labelling](pngs/customer_labelling.png)

## Key insights

- 📊 The majority of the customers falls into Mid-value segment, contributing around **$66.44M** in total revenue.

- 💹 Although the High-value customer count is significantly lower than Mid-value customer count they has the top most contribution of **$134.43M** and with a median ltv **~$9k**.

- 📉 Low-value customer's total ltv contribution falls ~30 times shorted than High-value customers despite having the same customer count.

 - cohort revenue trend shows a **downward pattern**, indicating a portential future revenue decline.

 - Customer engagement peaked in 2018, 2019, and 2022, resulting in a **20–25%** revenue lift compared to other years.

 - Customers acquired between **2016 - 2019** demonstrate the highlest life time value, highlighting these cohorts as the most valuable for business.

 - Customer status analysis uncovers high churn rate, which directly correlates to the decline in the total revenue trend. This signals an urgent strengthening of retention strategies to sustain growth.

 ## 🛠️ Tools used

#### - 🐘 Postgresql:
A powerful open-source Relational DataBase Management System (RDBMS) used to store, manage and query North_wind dataset.

#### - 🦫 Dbeaver:
My personal favourite database management tool for exploring, querying and managing relational data.

#### - 💻 Excel:
A powerful tool to organize data, perform data aggregations and make visuals.

## ⚒️ Project workflow

### - 🧹 Data cleaning and  preparation:

- Created a view called cohort_analysis to reduce the redundancy of joins and therefore making the workflow faster.

- The following query calculates, the total_net_revenue = quanity x netprice x exchangerate, Counts the number of orders by aggregation functions and GROUP BY clause, paired with join, CTE and windows functions.
.
```sql
CREATE OR REPLACE VIEW public.cohort_analysis AS 
WITH customer_revenue AS (
         SELECT s.customerkey,
            s.orderdate,
            sum(s.quantity * s.netprice * s.exchangerate) AS total_net_revenue,
            count(s.orderkey) AS num_orders,
            max(c.countryfull::text) AS countryfull,
            max(c.age) AS age,
            max(c.givenname::text) AS givenname,
            max(c.surname::text) AS surname
           FROM sales s
             JOIN customer c ON c.customerkey = s.customerkey
          GROUP BY s.customerkey, s.orderdate
        )
 SELECT customerkey,
    orderdate,
    total_net_revenue,
    num_orders,
    countryfull,
    age,
    concat(TRIM(BOTH FROM givenname), ' ', TRIM(BOTH FROM surname)) AS customer_name,
    min(orderdate) OVER (PARTITION BY customerkey) AS first_purchase_year,
    EXTRACT(year FROM min(orderdate) OVER (PARTITION BY customerkey)) AS cohort_year
   FROM customer_revenue cr;
   ```

   ### -👤 Customer segmentation analysis:

- The following query segments customers. Low-value(25th percentildivide customers by segmentse and lower), Mid-value(between 25th and 75th percentile) and High-value(75th percentile and above).

- Used aggregations, CTEs, CASE WHEN and GROUP BY to find the total_cusomter_ltv, customer_count and average and median ltvs for each customer segmentation.
```sql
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
```
### 🪢 Cohort analysis:

- The following query uses SUM and COUNT(DISTINCT) to find the total_revenue, total_customers and average_customer_revenue(customer_revenue) and buckets them into cohort_years.

```sql
SELECT
    cohort_year,
    SUM(total_net_revenue) AS total_revenue,
    COUNT(DISTINCT customerkey) AS total_customers,
    SUM(total_net_revenue) / COUNT(DISTINCT customerkey) AS customer_revenue
FROM cohort_analysis
WHERE
    orderdate = first_purchase_year
GROUP BY
    cohort_year
```
### - 👥 Retention analysis:

-The following query uses CTEs to find and store the global_last_purchase_year and a customer's last purchase year with the help of GROUP BY clause,then it uses it to segment the customers based on last 6 month time period.

```sql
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
```
## Conclusion

- This analysis explores Contoso_100k dataset to provide valuable business driver customer cohort staistics.

- The findings shows a downward pattern in the revenue trend, indicating a potential decline in the revenue in upcoming years.
 
- The analysis helps finding out the cohort patterns and revenue trends and thus helps fortifying the retention strategies.