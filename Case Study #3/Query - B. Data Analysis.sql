-- B. Data Analysis Questions
-- 1. How many customers has Foodie-Fi ever had?
SELECT
	COUNT(DISTINCT customer_id) AS customers_FoodieFi
FROM subscriptions;

-- 2. What is the monthly distribution of trial plan start_date values for our dataset
SELECT
    TO_CHAR(start_date, 'YYYY-MM') AS year_month,
    COUNT(customer_id) AS trial_subscriptions
FROM subscriptions
WHERE plan_id = 0
GROUP BY year_month
ORDER BY year_month;

-- 3. What plan start_date values occur after the year 2020 for our dataset? Show the breakdown by count of events for each plan_name
SELECT
    p.plan_name,
    COUNT(s.customer_id) AS events_after2020
FROM subscriptions s
JOIN plans p 
    ON s.plan_id = p.plan_id
WHERE s.start_date >= '2021-01-01'
GROUP BY p.plan_name
ORDER BY events_after2020 DESC;
-- 4. What is the customer count and percentage of customers who have churned rounded to 1 decimal place?
SELECT 
    COUNT(DISTINCT CASE WHEN plan_id = 4 THEN customer_id END) AS churn_count,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN plan_id = 4 THEN customer_id END) / 
        COUNT(DISTINCT customer_id), 
        1
    ) || '%' AS churn_percentage
FROM subscriptions;

-- 5. How many customers have churned straight after their initial free trial - what percentage is this rounded to the nearest whole number?
WITH five_cte AS (
    SELECT 
        customer_id,
        plan_id,
        LEAD(plan_id) OVER (PARTITION BY customer_id ORDER BY start_date) AS next_plan
    FROM subscriptions
)

SELECT 
    COUNT(CASE WHEN plan_id = 0 AND next_plan = 4 THEN 1 END) AS churn_after_trial,
    ROUND(
        100.0 * COUNT(CASE WHEN plan_id = 0 AND next_plan = 4 THEN 1 END) / 
        COUNT(DISTINCT customer_id), 
        0
    ) ||'%' AS churn_percentage
FROM five_cte;

-- 6. What is the number and percentage of customer plans after their initial free trial?
-- 7. What is the customer count and percentage breakdown of all 5 plan_name values at 2020-12-31?
-- How many customers have upgraded to an annual plan in 2020?
-- How many days on average does it take for a customer to an annual plan from the day they join Foodie-Fi?
-- Can you further breakdown this average value into 30 day periods (i.e. 0-30 days, 31-60 days etc)
-- How many customers downgraded from a pro monthly to a basic monthly plan in 2020
