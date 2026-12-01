--A. Pizza Metrics

-- Data Cleaning
-- Removing NULL records within the customer_orders table
UPDATE customer_orders
SET exclusions = CASE
    WHEN exclusions LIKE 'null' THEN ''
    ELSE exclusions
    END,
	extras = CASE
    WHEN extras is NULL or extras LIKE 'null' THEN ''
    ELSE extras
	END;

-- Removing NULL records within the runner_orders table
UPDATE runner_orders
SET pickup_time = CASE
    WHEN pickup_time = 'null' THEN ''
    ELSE pickup_time
	END,
	distance = CASE
	WHEN distance LIKE '%km' THEN TRIM('km' FROM distance)
    when distance LIKE 'null' THEN ''
    ELSE distance
    END,
    duration = CASE
	WHEN duration LIKE '%minutes' THEN TRIM('minutes' FROM duration)
    WHEN duration LIKE '%mins' THEN TRIM('mins' FROM duration)
    WHEN duration LIKE '%minute' THEN TRIM('minute' FROM duration)
    WHEN duration LIKE 'null' THEN ''
    ELSE duration
    END,
    cancellation = CASE
    WHEN cancellation LIKE 'null' OR cancellation IS NULL THEN ''
    ELSE cancellation
    END;
--1. How many pizzas were ordered?
SELECT 
	COUNT(*) as pizzas
FROM customer_orders;
--2. How many unique customer orders were made?
SELECT
	 COUNT(DISTINCT order_id) as unique_oders
 FROM customer_orders;
--3. How many successful orders were delivered by each runner?
SELECT
	runner_id,
	COUNT (*) as orders_delivered
FROM runner_orders
WHERE cancellation LIKE ''
GROUP BY runner_id
ORDER BY runner_id;
--4. How many of each type of pizza was delivered?
SELECT
	pizza_id,
	COUNT (*)
FROM customer_orders
GROUP BY pizza_id;
--5. How many Vegetarian and Meatlovers were ordered by each customer?
SELECT
    customer_id,
    COUNT(pizza_id) FILTER (WHERE pizza_id = 2) AS vegetarian_ordered,
    COUNT(pizza_id) FILTER (WHERE pizza_id = 1) AS meatlovers_ordered
FROM customer_orders
GROUP BY customer_id
ORDER BY customer_id;
--6. What was the maximum number of pizzas delivered in a single order?
WITH maxi_order AS (
  SELECT
      c.order_id,
      COUNT(*) AS pizzas_delivered
  FROM customer_orders c
  LEFT JOIN runner_orders r ON c.order_id=r.order_id
  WHERE cancellation LIKE ''
  GROUP BY c.order_id
  ORDER BY c.order_id
)

SELECT
    order_id,
    pizzas_delivered
FROM maxi_order
WHERE pizzas_delivered = (SELECT MAX(pizzas_delivered) FROM maxi_order);
--7. For each customer, how many delivered pizzas had at least 1 change and how many had no changes?
SELECT
    COALESCE(c.customer_id::VARCHAR, 'Total') AS customer_id,
    SUM(CASE WHEN c.exclusions = '' AND c.extras = '' THEN 1 ELSE 0 END) AS no_change,
    SUM(CASE WHEN c.exclusions != '' OR c.extras != '' THEN 1 ELSE 0 END) AS one_change_at_least
FROM customer_orders c
LEFT JOIN runner_orders r 
    ON c.order_id = r.order_id
WHERE r.cancellation = ''
GROUP BY ROLLUP(c.customer_id)
ORDER BY 
    CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END, 
    c.customer_id;
--8. How many pizzas were delivered that had both exclusions and extras?
WITH odboth AS (
    SELECT 
        order_id,
        CASE 
            WHEN exclusions != '' AND extras != '' THEN 'Both'
  			WHEN exclusions = '' AND extras != '' THEN 'Just extras'
  			WHEN exclusions != '' AND extras = '' THEN 'Just exclusions'
            ELSE 'No' 
        END AS order_with_both
    FROM customer_orders
)

SELECT COUNT(*) 
FROM odboth
WHERE order_with_both = 'Both';

--9. What was the total volume of pizzas ordered for each hour of the day?
 SELECT
 	EXTRACT(HOUR FROM order_time) AS hour,
 	COUNT(*)
FROM customer_orders
GROUP BY EXTRACT(HOUR FROM order_time)
ORDER BY hour;
--10. What was the volume of orders for each day of the week?
SELECT 
    TO_CHAR(order_time, 'Day') AS day_week, 
    COUNT(order_id) AS volume_orders
FROM 
    customer_orders
GROUP BY TO_CHAR(order_time, 'Day')
ORDER BY volume_orders DESC;
