-- B. Customer Transactions
-- 1. What is the unique count and total amount for each transaction type?
SELECT
	txn_type,
    COUNT(txn_type),
    SUM(txn_amount) AS total_amount
FROM customer_transactions
GROUP BY txn_type;
-- 2. What is the average total historical deposit counts and amounts for all customers?
WITH cte_customer AS(
  SELECT
  	  customer_id,
      COUNT(txn_type) AS deposit_count,
      AVG(txn_amount) AS total_deposit_amount
  FROM customer_transactions
  WHERE txn_type = 'deposit'
  GROUP BY customer_id
)

SELECT
	ROUND(AVG(deposit_count), 2) AS avg_deposit_count,
    ROUND(AVG(total_deposit_amount), 2) AS avg_deposit_amount
FROM cte_customer;

-- 3. For each month - how many Data Bank customers make more than 1 deposit and either 1 purchase or 1 withdrawal in a single month?
WITH monthly_activity AS (
    SELECT 
        TO_CHAR(txn_date, 'YYYY-MM') AS txn_month,
        customer_id,
        COUNT(CASE WHEN txn_type = 'deposit' THEN 1 END) AS deposit_count,
        COUNT(CASE WHEN txn_type = 'purchase' THEN 1 END) AS purchase_count,
        COUNT(CASE WHEN txn_type = 'withdrawal' THEN 1 END) AS withdrawal_count
    FROM customer_transactions
    GROUP BY txn_month, customer_id
)

SELECT 
    txn_month,
    COUNT(customer_id) AS customer_count
FROM monthly_activity
WHERE deposit_count > 1 
  AND (purchase_count >= 1 OR withdrawal_count >= 1)
GROUP BY txn_month
ORDER BY txn_month;

-- 4. What is the closing balance for each customer at the end of the month?
WITH monthly_transactions AS (
    SELECT 
        customer_id,
        (DATE_TRUNC('month', txn_date) + INTERVAL '1 month - 1 day')::DATE AS month_end,
        SUM(
            CASE 
                WHEN txn_type = 'deposit' THEN txn_amount
                ELSE -txn_amount
            END
        ) AS net_amount
    FROM customer_transactions
    GROUP BY customer_id, month_end
)

SELECT 
    customer_id,
    month_end,
    SUM(net_amount) OVER (
        PARTITION BY customer_id 
        ORDER BY month_end
    ) AS closing_balance
FROM monthly_transactions
ORDER BY customer_id, month_end;

-- 5. What is the percentage of customers who increase their closing balance by more than 5%?
WITH monthly_transactions AS (
    SELECT 
        customer_id,
        DATE_TRUNC('month', txn_date)::DATE AS txn_month,
        SUM(
            CASE 
                WHEN txn_type = 'deposit' THEN txn_amount
                ELSE -txn_amount
            END
        ) AS net_amount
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
),
ranked_balances AS (
    SELECT 
        customer_id,
        closing_balance,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY txn_month ASC) AS rn_first,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY txn_month DESC) AS rn_last
    FROM closing_balances
),
first_and_last AS (
    SELECT 
        customer_id,
        MAX(CASE WHEN rn_first = 1 THEN closing_balance END) AS first_balance,
        MAX(CASE WHEN rn_last = 1 THEN closing_balance END) AS last_balance
    FROM ranked_balances
    GROUP BY customer_id
)

SELECT 
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE first_balance != 0
              AND ((last_balance - first_balance) / ABS(first_balance)) > 0.05
        ) / COUNT(*),
        2
    ) || '%' AS pct_customers_increased_5pct
FROM first_and_last;
