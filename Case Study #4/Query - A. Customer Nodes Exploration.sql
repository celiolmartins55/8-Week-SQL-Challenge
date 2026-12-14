-- A. Customer Nodes Exploration
-- 1. How many unique nodes are there on the Data Bank system?
SELECT
	COUNT(DISTINCT node_id)
FROM customer_nodes;

-- 2. What is the number of nodes per region?
SELECT
	re.region_name,
	COUNT(DISTINCT cn.node_id)
FROM customer_nodes cn
LEFT JOIN regions re ON cn.region_id=re.region_id
GROUP BY re.region_name
ORDER BY re.region_name;

-- 3. How many customers are allocated to each region?
SELECT
	re.region_name,
	COUNT(cn.customer_id)
FROM customer_nodes cn
LEFT JOIN regions re ON cn.region_id=re.region_id
GROUP BY re.region_name
ORDER BY re.region_name;

-- 4. How many days on average are customers reallocated to a different node?
SELECT 
    ROUND(AVG(end_date - start_date), 1) AS avg_reallocation_days
FROM customer_nodes
WHERE end_date != '9999-12-31';

-- 5. What is the median, 80th and 95th percentile for this same reallocation days metric for each region?
SELECT 
    re.region_name,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cn.end_date - cn.start_date)::NUMERIC, 
        1
    ) AS median,
    ROUND(
        PERCENTILE_CONT(0.8) WITHIN GROUP (ORDER BY cn.end_date - cn.start_date)::NUMERIC, 
        1
    ) AS percentile_80th,
    ROUND(
        PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY cn.end_date - cn.start_date)::NUMERIC, 
        1
    ) AS percentile_95th
FROM customer_nodes cn
JOIN regions re 
    ON cn.region_id = re.region_id
WHERE cn.end_date != '9999-12-31'
GROUP BY re.region_name
ORDER BY re.region_name;
