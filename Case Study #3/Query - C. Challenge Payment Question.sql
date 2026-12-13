-- C. Challenge Payment Question
-- The Foodie-Fi team wants you to create a new payments table for the year 2020 that includes amounts paid by each customer in the subscriptions table with the following requirements:
-- monthly payments always occur on the same day of month as the original start_date of any monthly paid plan
-- upgrades from basic to monthly or pro plans are reduced by the current paid amount in that month and start immediately
-- upgrades from pro monthly to pro annual are paid at the end of the current billing period and also starts at the end of the month period
-- once a customer churns they will no longer make payments

CREATE TABLE foodie_fi.payments AS
WITH RECURSIVE base_subscriptions AS (
    SELECT 
        s.customer_id,
        s.plan_id,
        p.plan_name,
        s.start_date,
        p.price,
        LEAD(s.start_date) OVER (
            PARTITION BY s.customer_id 
            ORDER BY s.start_date
        ) AS next_date
    FROM foodie_fi.subscriptions s
    JOIN foodie_fi.plans p 
        ON s.plan_id = p.plan_id
    WHERE s.plan_id != 0
      AND s.start_date <= '2020-12-31'
),
recurring_payments AS (
    SELECT 
        customer_id,
        plan_id,
        plan_name,
        start_date AS payment_date,
        price AS amount,
        LEAST(COALESCE(next_date - 1, '2020-12-31'::DATE), '2020-12-31'::DATE) AS end_date
    FROM base_subscriptions
    WHERE plan_id != 4

    UNION ALL

    SELECT 
        customer_id,
        plan_id,
        plan_name,
        (payment_date + INTERVAL '1 month')::DATE AS payment_date,
        amount,
        end_date
    FROM recurring_payments
    WHERE plan_id IN (1, 2)
      AND (payment_date + INTERVAL '1 month')::DATE <= end_date
),
adjusted_payments AS (
    SELECT 
        customer_id,
        plan_id,
        plan_name,
        payment_date,
        CASE 
            WHEN plan_id IN (2, 3) 
             AND LAG(plan_id) OVER (PARTITION BY customer_id ORDER BY payment_date) = 1 
            THEN amount - LAG(amount) OVER (PARTITION BY customer_id ORDER BY payment_date)
            ELSE amount
        END AS amount,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY payment_date) AS payment_order
    FROM recurring_payments
)

SELECT 
    customer_id,
    plan_id,
    plan_name,
    payment_date,
    amount,
    payment_order
FROM adjusted_payments
ORDER BY customer_id, payment_date;

