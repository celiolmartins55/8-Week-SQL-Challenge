-- D. Pricing and Ratings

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

-- Removing NULL values and standardising records within the runner_orders table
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

-- Altering the type of several columns
ALTER TABLE runner_orders
ALTER COLUMN pickup_time TYPE TIMESTAMP USING NULLIF(pickup_time, '')::TIMESTAMP,
ALTER COLUMN distance TYPE NUMERIC USING NULLIF(distance, '')::NUMERIC,
ALTER COLUMN duration TYPE INTEGER USING NULLIF(duration, '')::INTEGER;

-- 1.If a Meat Lovers pizza costs $12 and Vegetarian costs $10 and there were no charges for changes - how much money has Pizza Runner made so far if there are no delivery fees?
SELECT
	SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 
        	 WHEN pn.pizza_name = 'Vegetarian' THEN 10 
        	 ELSE 0 END) AS money_made
FROM customer_orders co
LEFT JOIN pizza_names pn ON co.pizza_id=pn.pizza_id;
-- 2. What if there was an additional $1 charge for any pizza extras? - Add cheese is $1 extra
WITH numbered_orders AS (
    SELECT 
        pizza_id,
        extras,
        ROW_NUMBER() OVER (ORDER BY order_id) AS record_id
    FROM customer_orders
),extras_cte AS (
     SELECT 
        record_id,
        TRIM(UNNEST(STRING_TO_ARRAY(extras, ',')))::INTEGER AS topping_id
     FROM numbered_orders
),two_cte AS (
	 SELECT
		 co.record_id,
  		 pizza_id,
		 COUNT(ec.topping_id) AS extras_count
  	 FROM numbered_orders co LEFT JOIN extras_cte ec ON co.record_id=ec.record_id
  	 GROUP BY co.record_id, co.pizza_id
)


SELECT
	SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 + extras_count
        	 WHEN pn.pizza_name = 'Vegetarian' THEN 10 + extras_count
        	 ELSE 0 END) AS money_made
FROM two_cte tc
LEFT JOIN pizza_names pn ON tc.pizza_id=pn.pizza_id;
-- 3. The Pizza Runner team now wants to add an additional ratings system that allows customers to rate their runner, how would you design an additional table for this new dataset - generate a schema for this new table and insert your own data for ratings for each successful customer order between 1 to 5.
-- 4. Using your newly generated table - can you join all of the information together to form a table which has the following information for successful deliveries? 
-- customer_id
-- order_id
-- runner_id
-- rating
-- order_time
-- pickup_time
-- Time between order and pickup
-- Delivery duration
-- Average speed
-- Total number of pizzas
-- 5. If a Meat Lovers pizza was $12 and Vegetarian $10 fixed prices with no cost for extras and each runner is paid $0.30 per kilometre traveled - how much money does Pizza Runner have left over after these deliveries?
