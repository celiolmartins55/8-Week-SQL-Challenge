# 🧑🏽 Case Study #3 - A. Customer Journey 
### Based off the 8 sample customers provided in the sample from the subscriptions table, write a brief description about each customer’s onboarding journey. Try to keep it as short as possible - you may also want to run some sort of join to make your explanations a bit easier!

---
    SELECT 
        sub.*,
        pl.plan_name,
        pl.price
    FROM subscriptions sub
    LEFT JOIN plans pl ON pl.plan_id = sub.plan_id
    WHERE customer_id IN ('1','2','11','13','15','16','18','19')
    ORDER by customer_id, start_date;

| customer_id | plan_id | start_date | plan_name     | price  |
| ----------- | ------- | ---------- | ------------- | ------ |
| 1           | 0       | 2020-08-01 | trial         | 0.00   |
| 1           | 1       | 2020-08-08 | basic monthly | 9.90   |
| 2           | 0       | 2020-09-20 | trial         | 0.00   |
| 2           | 3       | 2020-09-27 | pro annual    | 199.00 |
| 11          | 0       | 2020-11-19 | trial         | 0.00   |
| 11          | 4       | 2020-11-26 | churn         |        |
| 13          | 0       | 2020-12-15 | trial         | 0.00   |
| 13          | 1       | 2020-12-22 | basic monthly | 9.90   |
| 13          | 2       | 2021-03-29 | pro monthly   | 19.90  |
| 15          | 0       | 2020-03-17 | trial         | 0.00   |
| 15          | 2       | 2020-03-24 | pro monthly   | 19.90  |
| 15          | 4       | 2020-04-29 | churn         |        |
| 16          | 0       | 2020-05-31 | trial         | 0.00   |
| 16          | 1       | 2020-06-07 | basic monthly | 9.90   |
| 16          | 3       | 2020-10-21 | pro annual    | 199.00 |
| 18          | 0       | 2020-07-06 | trial         | 0.00   |
| 18          | 2       | 2020-07-13 | pro monthly   | 19.90  |
| 19          | 0       | 2020-06-22 | trial         | 0.00   |
| 19          | 2       | 2020-06-29 | pro monthly   | 19.90  |
| 19          | 3       | 2020-08-29 | pro annual    | 199.00 |

- The first insight is that all customers started with the one-week free trial;
- Customer 1: Converted to the basic monthly subscription post-trial;
- Customer 2: Converted to the annual pro tier post-trial;
- Customer 11: Churned immediately after completing the free trial;
- Customer 13: Transitioned to the basic monthly subscription after the trial, and subsequently upgraded to the pro monthly plan;
- Customer 15: Churned after just one month on the pro plan;
- Customer 16: After four and a half months on the basic monthly subscription, upgraded to the annual pro plan;
- Customer 18: Converted to the pro monthly subscription post-trial;
- Customer 19: Maintained the pro monthly subscription for two months before upgrading to the annual pro.
