# ⚔ Case Study #4 - C. Data Allocation Challenge

**Option 1: data is allocated based off the amount of money at the end of the previous month**

    WITH monthly_transactions AS (
        SELECT 
            customer_id,
            DATE_TRUNC('month', txn_date)::DATE AS txn_month,
            SUM(CASE WHEN txn_type = 'deposit' THEN txn_amount ELSE -txn_amount END) AS net_amount
        FROM data_bank.customer_transactions
        GROUP BY customer_id, DATE_TRUNC('month', txn_date)
    ),
    closing_balances AS (
        SELECT 
            customer_id,
            txn_month,
            SUM(net_amount) OVER (
                PARTITION BY customer_id 
                ORDER BY txn_month
            ) AS closing_balance
        FROM monthly_transactions
    )
    
    SELECT 
        COALESCE(TO_CHAR(txn_month + INTERVAL '1 month', 'YYYY-MM'),'Total') AS month_date,
        SUM(GREATEST(closing_balance, 0)) AS data_required
    FROM closing_balances
    GROUP BY ROLLUP(txn_month)
    ORDER BY txn_month;

| month_date | data_required |
| ---------- | ------------- |
| 2020-02    | 235595        |
| 2020-03    | 238492        |
| 2020-04    | 240065        |
| 2020-05    | 157033        |
| Total      | 871185        |

---
**Option 2: data is allocated on the average amount of money kept in the account in the previous 30 days**

    WITH running_balances AS (
        SELECT 
            customer_id,
            DATE_TRUNC('month', txn_date)::DATE AS txn_month,
            SUM(CASE WHEN txn_type = 'deposit' THEN txn_amount ELSE -txn_amount END) OVER (
                PARTITION BY customer_id 
                ORDER BY txn_date 
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS running_balance
        FROM data_bank.customer_transactions
    ),
    monthly_avg_balance AS (
        SELECT 
            customer_id,
            txn_month,
            AVG(running_balance) AS avg_balance
        FROM running_balances
        GROUP BY customer_id, txn_month
    )
    
    SELECT 
        COALESCE(TO_CHAR(txn_month + INTERVAL '1 month', 'YYYY-MM'),'Total') AS month_date,
        ROUND(SUM(GREATEST(avg_balance, 0)), 2) AS data_required
    FROM monthly_avg_balance
    GROUP BY ROLLUP(txn_month)
    ORDER BY txn_month;

| month_date | data_required |
| ---------- | ------------- |
| 2020-02    | 222190.10     |
| 2020-03    | 230257.16     |
| 2020-04    | 235619.28     |
| 2020-05    | 152071.02     |
| Total      | 840137.56     |

---
**Option 3: data is updated real-time**

    WITH running_balances AS (
        SELECT 
            customer_id,
            DATE_TRUNC('month', txn_date)::DATE AS txn_month,
            SUM(CASE WHEN txn_type = 'deposit' THEN txn_amount ELSE -txn_amount END) OVER (
                PARTITION BY customer_id 
                ORDER BY txn_date 
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS running_balance
        FROM data_bank.customer_transactions
    ),
    monthly_max_balance AS (
        SELECT 
            customer_id,
            txn_month,
            MAX(running_balance) AS max_balance
        FROM running_balances
        GROUP BY customer_id, txn_month
    )
    
    SELECT 
        COALESCE(TO_CHAR(txn_month + INTERVAL '1 month', 'YYYY-MM'),'Total') AS month_date,
        SUM(GREATEST(max_balance, 0)) AS data_required
    FROM monthly_max_balance
    GROUP BY ROLLUP(txn_month)
    ORDER BY txn_month;

| month_date | data_required |
| ---------- | ------------- |
| 2020-02    | 363998        |
| 2020-03    | 353655        |
| 2020-04    | 353231        |
| 2020-05    | 188025        |
| Total      | 1258909       |

---

[View on DB Fiddle](https://www.db-fiddle.com/f/2GtQz4wZtuNNu7zXH5HtV4/3)
