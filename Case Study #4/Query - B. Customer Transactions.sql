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
-- 4. What is the closing balance for each customer at the end of the month?
-- 5. What is the percentage of customers who increase their closing balance by more than 5%?
