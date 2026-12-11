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
    ) || '%' AS percentage
FROM subscriptions;

-- 5. How many customers have churned straight after their initial free trial - what percentage is this rounded to the nearest whole number?
WITH customer_journey AS (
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
    ) ||'%' AS percentage
FROM customer_journey;

-- 6. What is the number and percentage of customer plans after their initial free trial?
WITH customer_journey AS (
    SELECT 
        customer_id,
        plan_id,
        LEAD(plan_id) OVER (PARTITION BY customer_id ORDER BY start_date) AS next_plan
    FROM subscriptions
)

SELECT 
    p.plan_name,
    COUNT(c.customer_id) AS conversions,
    ROUND(
        100.0 * COUNT(c.customer_id) / (SELECT COUNT(DISTINCT customer_id) FROM subscriptions), 
        1
    )||'%' AS percentage
FROM customer_journey c
JOIN plans p 
    ON c.next_plan = p.plan_id
WHERE c.plan_id = 0 
  AND c.next_plan IS NOT NULL
GROUP BY p.plan_name, c.next_plan
ORDER BY c.next_plan;

-- 7. What is the customer count and percentage breakdown of all 5 plan_name values at 2020-12-31?
WITH customer_history AS (
    SELECT 
        customer_id,
        plan_id,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY start_date DESC) AS rn
    FROM subscriptions
    WHERE start_date <= '2020-12-31'
),
print AS (
    SELECT 
        customer_id,
        plan_id
    FROM customer_history
    WHERE rn = 1
)

SELECT 
    p.plan_name,
    COUNT(s.customer_id) AS customer_count,
    ROUND(
        100.0 * COUNT(s.customer_id) / (SELECT COUNT(DISTINCT customer_id) FROM subscriptions), 
        1
    )||'%' AS percentage
FROM print s
JOIN plans p 
    ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY p.plan_id;

-- 8. How many customers have upgraded to an annual plan in 2020?
WITH customer_journey2 AS (
    SELECT 
        customer_id,
        plan_id,
        LEAD(plan_id) OVER (PARTITION BY customer_id ORDER BY start_date) AS next_plan,
  		start_date
    FROM subscriptions
  	WHERE start_date <= '2020-12-31'
)

SELECT 
    COUNT(CASE WHEN plan_id IN ('1','2') AND next_plan = 3 THEN 1 END) AS upgraded_to_annual,
    ROUND(
        100.0 * COUNT(CASE WHEN plan_id IN ('1','2') AND next_plan = 3 THEN 1 END) / 
        COUNT(DISTINCT customer_id), 
        1
    ) ||'%' AS percentage
FROM customer_journey2;

-- 9. How many days on average does it take for a customer to an annual plan from the day they join Foodie-Fi?
WITH trial_plan AS (
    SELECT 
        customer_id,
        start_date AS trial_date
    FROM subscriptions
    WHERE plan_id = 0
),
annual_plan AS (
    SELECT 
        customer_id,
        start_date AS annual_date
    FROM subscriptions
    WHERE plan_id = 3
)

SELECT
    ROUND(AVG(a.annual_date - t.trial_date), 0) AS avg_days_to_annual
FROM trial_plan t
JOIN annual_plan a 
    ON t.customer_id = a.customer_id;
    
-- 10. Can you further breakdown this average value into 30 day periods (i.e. 0-30 days, 31-60 days etc)
WITH trial_plan AS (
    SELECT customer_id, start_date AS trial_date
    FROM subscriptions
    WHERE plan_id = 0
),
annual_plan AS (
    SELECT customer_id, start_date AS annual_date
    FROM subscriptions
    WHERE plan_id = 3
),
days_to_upgrade AS (
    SELECT 
        t.customer_id,
        (a.annual_date - t.trial_date) AS days_diff,
        GREATEST(1, CEIL((a.annual_date - t.trial_date) / 30.0)) AS time_period
    FROM trial_plan t
    JOIN annual_plan a 
        ON t.customer_id = a.customer_id
)

SELECT 
    CASE 
        WHEN time_period = 1 THEN '0-30 days'
        ELSE ((time_period - 1) * 30 + 1) || '-' || (time_period * 30) || ' days'
    END AS breakdown_period,
    COUNT(customer_id) AS customer_count
FROM days_to_upgrade
GROUP BY time_period
ORDER BY time_period;

-- 11. How many customers downgraded from a pro monthly to a basic monthly plan in 2020?
WITH customer_journey2 AS (
    SELECT 
        customer_id,
        plan_id,
        LEAD(plan_id) OVER (PARTITION BY customer_id ORDER BY start_date) AS next_plan,
  		start_date
    FROM subscriptions
  	WHERE start_date <= '2020-12-31'
)

SELECT 
    COUNT(CASE WHEN plan_id = 2 AND next_plan = 1 THEN 1 END) AS downgraded_to_basic
FROM customer_journey2;
