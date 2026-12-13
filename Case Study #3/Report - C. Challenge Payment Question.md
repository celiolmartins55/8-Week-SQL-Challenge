# 💰 Case Study #3 - C. Challenge Payment Question. 
### The Foodie-Fi team wants you to create a new payments table for the year 2020 that includes amounts paid by each customer in the subscriptions table with the following requirements:

- Monthly payments always occur on the same day of month as the original start_date of any monthly paid plan;
- Upgrades from basic to monthly or pro plans are reduced by the current paid amount in that month and start immediately;
- Upgrades from pro monthly to pro annual are paid at the end of the current billing period and also starts at the end of the month period;
- Once a customer churns they will no longer make payments.

**Create the table**

 ```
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

```



**Display the example**

    SELECT * 
    FROM foodie_fi.payments
    WHERE customer_id IN (1, 2, 13, 15, 16, 18, 19);

| customer_id | plan_id | plan_name     | payment_date | amount | payment_order |
| ----------- | ------- | ------------- | ------------ | ------ | ------------- |
| 1           | 1       | basic monthly | 2020-08-08   | 9.90   | 1             |
| 1           | 1       | basic monthly | 2020-09-08   | 9.90   | 2             |
| 1           | 1       | basic monthly | 2020-10-08   | 9.90   | 3             |
| 1           | 1       | basic monthly | 2020-11-08   | 9.90   | 4             |
| 1           | 1       | basic monthly | 2020-12-08   | 9.90   | 5             |
| 2           | 3       | pro annual    | 2020-09-27   | 199.00 | 1             |
| 13          | 1       | basic monthly | 2020-12-22   | 9.90   | 1             |
| 15          | 2       | pro monthly   | 2020-03-24   | 19.90  | 1             |
| 15          | 2       | pro monthly   | 2020-04-24   | 19.90  | 2             |
| 16          | 1       | basic monthly | 2020-06-07   | 9.90   | 1             |
| 16          | 1       | basic monthly | 2020-07-07   | 9.90   | 2             |
| 16          | 1       | basic monthly | 2020-08-07   | 9.90   | 3             |
| 16          | 1       | basic monthly | 2020-09-07   | 9.90   | 4             |
| 16          | 1       | basic monthly | 2020-10-07   | 9.90   | 5             |
| 16          | 3       | pro annual    | 2020-10-21   | 189.10 | 6             |
| 18          | 2       | pro monthly   | 2020-07-13   | 19.90  | 1             |
| 18          | 2       | pro monthly   | 2020-08-13   | 19.90  | 2             |
| 18          | 2       | pro monthly   | 2020-09-13   | 19.90  | 3             |
| 18          | 2       | pro monthly   | 2020-10-13   | 19.90  | 4             |
| 18          | 2       | pro monthly   | 2020-11-13   | 19.90  | 5             |
| 18          | 2       | pro monthly   | 2020-12-13   | 19.90  | 6             |
| 19          | 2       | pro monthly   | 2020-06-29   | 19.90  | 1             |
| 19          | 2       | pro monthly   | 2020-07-29   | 19.90  | 2             |
| 19          | 3       | pro annual    | 2020-08-29   | 199.00 | 3             |

---

[View on DB Fiddle](https://www.db-fiddle.com/f/rHJhRrXy5hbVBNJ6F6b9gJ/16)
