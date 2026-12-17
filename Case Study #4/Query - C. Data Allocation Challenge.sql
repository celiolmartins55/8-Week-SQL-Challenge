-- Option 1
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
