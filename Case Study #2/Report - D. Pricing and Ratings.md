**Schema (PostgreSQL v13)**

    CREATE SCHEMA pizza_runner;
    SET search_path = pizza_runner;
    
    DROP TABLE IF EXISTS runners;
    CREATE TABLE runners (
      "runner_id" INTEGER,
      "registration_date" DATE
    );
    INSERT INTO runners
      ("runner_id", "registration_date")
    VALUES
      (1, '2021-01-01'),
      (2, '2021-01-03'),
      (3, '2021-01-08'),
      (4, '2021-01-15');
    
    
    DROP TABLE IF EXISTS customer_orders;
    CREATE TABLE customer_orders (
      "order_id" INTEGER,
      "customer_id" INTEGER,
      "pizza_id" INTEGER,
      "exclusions" VARCHAR(4),
      "extras" VARCHAR(4),
      "order_time" TIMESTAMP
    );
    
    INSERT INTO customer_orders
      ("order_id", "customer_id", "pizza_id", "exclusions", "extras", "order_time")
    VALUES
      ('1', '101', '1', '', '', '2020-01-01 18:05:02'),
      ('2', '101', '1', '', '', '2020-01-01 19:00:52'),
      ('3', '102', '1', '', '', '2020-01-02 23:51:23'),
      ('3', '102', '2', '', NULL, '2020-01-02 23:51:23'),
      ('4', '103', '1', '4', '', '2020-01-04 13:23:46'),
      ('4', '103', '1', '4', '', '2020-01-04 13:23:46'),
      ('4', '103', '2', '4', '', '2020-01-04 13:23:46'),
      ('5', '104', '1', 'null', '1', '2020-01-08 21:00:29'),
      ('6', '101', '2', 'null', 'null', '2020-01-08 21:03:13'),
      ('7', '105', '2', 'null', '1', '2020-01-08 21:20:29'),
      ('8', '102', '1', 'null', 'null', '2020-01-09 23:54:33'),
      ('9', '103', '1', '4', '1, 5', '2020-01-10 11:22:59'),
      ('10', '104', '1', 'null', 'null', '2020-01-11 18:34:49'),
      ('10', '104', '1', '2, 6', '1, 4', '2020-01-11 18:34:49');
    
    
    DROP TABLE IF EXISTS runner_orders;
    CREATE TABLE runner_orders (
      "order_id" INTEGER,
      "runner_id" INTEGER,
      "pickup_time" VARCHAR(19),
      "distance" VARCHAR(7),
      "duration" VARCHAR(10),
      "cancellation" VARCHAR(23)
    );
    
    INSERT INTO runner_orders
      ("order_id", "runner_id", "pickup_time", "distance", "duration", "cancellation")
    VALUES
      ('1', '1', '2020-01-01 18:15:34', '20km', '32 minutes', ''),
      ('2', '1', '2020-01-01 19:10:54', '20km', '27 minutes', ''),
      ('3', '1', '2020-01-03 00:12:37', '13.4km', '20 mins', NULL),
      ('4', '2', '2020-01-04 13:53:03', '23.4', '40', NULL),
      ('5', '3', '2020-01-08 21:10:57', '10', '15', NULL),
      ('6', '3', 'null', 'null', 'null', 'Restaurant Cancellation'),
      ('7', '2', '2020-01-08 21:30:45', '25km', '25mins', 'null'),
      ('8', '2', '2020-01-10 00:15:02', '23.4 km', '15 minute', 'null'),
      ('9', '2', 'null', 'null', 'null', 'Customer Cancellation'),
      ('10', '1', '2020-01-11 18:50:20', '10km', '10minutes', 'null');
    
    
    DROP TABLE IF EXISTS pizza_names;
    CREATE TABLE pizza_names (
      "pizza_id" INTEGER,
      "pizza_name" TEXT
    );
    INSERT INTO pizza_names
      ("pizza_id", "pizza_name")
    VALUES
      (1, 'Meatlovers'),
      (2, 'Vegetarian');
    
    
    DROP TABLE IF EXISTS pizza_recipes;
    CREATE TABLE pizza_recipes (
      "pizza_id" INTEGER,
      "toppings" TEXT
    );
    INSERT INTO pizza_recipes
      ("pizza_id", "toppings")
    VALUES
      (1, '1, 2, 3, 4, 5, 6, 8, 10'),
      (2, '4, 6, 7, 9, 11, 12');
    
    
    DROP TABLE IF EXISTS pizza_toppings;
    CREATE TABLE pizza_toppings (
      "topping_id" INTEGER,
      "topping_name" TEXT
    );
    INSERT INTO pizza_toppings
      ("topping_id", "topping_name")
    VALUES
      (1, 'Bacon'),
      (2, 'BBQ Sauce'),
      (3, 'Beef'),
      (4, 'Cheese'),
      (5, 'Chicken'),
      (6, 'Mushrooms'),
      (7, 'Onions'),
      (8, 'Pepperoni'),
      (9, 'Peppers'),
      (10, 'Salami'),
      (11, 'Tomatoes'),
      (12, 'Tomato Sauce');

---

**Query #1**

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

There are no results to be displayed.

---
**Query #2**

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

There are no results to be displayed.

---
**Query #3**

    -- Altering the type of several columns
    ALTER TABLE runner_orders
    ALTER COLUMN pickup_time TYPE TIMESTAMP USING NULLIF(pickup_time, '')::TIMESTAMP,
    ALTER COLUMN distance TYPE NUMERIC USING NULLIF(distance, '')::NUMERIC,
    ALTER COLUMN duration TYPE INTEGER USING NULLIF(duration, '')::INTEGER;

There are no results to be displayed.

---
**Query #4**

    -- 1.If a Meat Lovers pizza costs $12 and Vegetarian costs $10 and there were no charges for changes - how much money has Pizza Runner made so far if there are no delivery fees?
    SELECT
    	SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 
            	 WHEN pn.pizza_name = 'Vegetarian' THEN 10 
            	 ELSE 0 END) AS money_made
    FROM customer_orders co
    LEFT JOIN pizza_names pn ON co.pizza_id=pn.pizza_id 
    LEFT JOIN runner_orders ru ON co.order_id=ru.order_id
    WHERE ru.cancellation LIKE '';

| money_made |
| ---------- |
| 138        |

---
**Query #5**

    -- 2. What if there was an additional $1 charge for any pizza extras? - Add cheese is $1 extra
    WITH numbered_orders AS (
        SELECT
      		order_id,	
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
      		 order_id,
    		 co.record_id,
      		 pizza_id,
    		 COUNT(ec.topping_id) AS extras_count
      	 FROM numbered_orders co LEFT JOIN extras_cte ec ON co.record_id=ec.record_id
      	 GROUP BY co.order_id,co.record_id, co.pizza_id
    )
    
    
    SELECT
    	SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 + extras_count
            	 WHEN pn.pizza_name = 'Vegetarian' THEN 10 + extras_count
            	 ELSE 0 END) AS money_made
    FROM two_cte tc
    LEFT JOIN pizza_names pn ON tc.pizza_id=pn.pizza_id
    LEFT JOIN runner_orders ru ON tc.order_id=ru.order_id
    WHERE ru.cancellation LIKE '';

| money_made |
| ---------- |
| 142        |

---
**Query #6**

    -- 3. The Pizza Runner team now wants to add an additional ratings system that allows customers to rate their runner, how would you design an additional table for this new dataset - generate a schema for this new table and insert your own data for ratings for each successful customer order between 1 to 5.
    CREATE TABLE runner_ratings (
      "order_id" INTEGER,
      "rating" CHAR(1)
    );

There are no results to be displayed.

---
**Query #7**

    INSERT INTO runner_ratings
     ("order_id","rating")
    VALUES
      ('1', '2'),
      ('2','3'),
      ('3', '3'),
      ('4', '2'),
      ('5', '3'),
      ('6', ''),
      ('7', '4'),
      ('8', '5'),
      ('9', ''),
      ('10', '5');

There are no results to be displayed.

---
**Query #8**

    SELECT *
    FROM runner_ratings;

| order_id | rating |
| -------- | ------ |
| 1        | 2      |
| 2        | 3      |
| 3        | 3      |
| 4        | 2      |
| 5        | 3      |
| 6        |        |
| 7        | 4      |
| 8        | 5      |
| 9        |        |
| 10       | 5      |

---
**Query #9**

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
    SELECT
    	co.customer_id,
        co.order_id,
        ru.runner_id,
        rr.rating,
        co.order_time,
        COALESCE(ru.pickup_time::VARCHAR,''),
        COALESCE(ROUND(EXTRACT(EPOCH FROM (ru.pickup_time-co.order_time)/60)::NUMERIC,0) || ' minutes','')  AS long_order,
        COALESCE(ru.duration::VARCHAR||' minutes','') AS Delivery_duration,
        COALESCE(ROUND((ru.distance/ (ru.duration::numeric/60)),2)::VARCHAR||' km/h','') AS avg_speed,
        COUNT(co.order_id) AS totaL_pizzas
    FROM customer_orders co 
    LEFT JOIN runner_orders ru ON co.order_id=ru.order_id
    LEFT JOIN runner_ratings rr ON co.order_id=rr.order_id
    GROUP BY co.order_id, co.customer_id, ru.runner_id, rr.rating, co.order_time, ru.pickup_time, ru.duration, avg_speed;

| customer_id | order_id | runner_id | rating | order_time          | coalesce            | long_order | delivery_duration | avg_speed  | total_pizzas |
| ----------- | -------- | --------- | ------ | ------------------- | ------------------- | ---------- | ----------------- | ---------- | ------------ |
| 101         | 1        | 1         | 2      | 2020-01-01 18:05:02 | 2020-01-01 18:15:34 | 11 minutes | 32 minutes        | 37.50 km/h | 1            |
| 101         | 2        | 1         | 3      | 2020-01-01 19:00:52 | 2020-01-01 19:10:54 | 10 minutes | 27 minutes        | 44.44 km/h | 1            |
| 102         | 3        | 1         | 3      | 2020-01-02 23:51:23 | 2020-01-03 00:12:37 | 21 minutes | 20 minutes        | 40.20 km/h | 2            |
| 103         | 4        | 2         | 2      | 2020-01-04 13:23:46 | 2020-01-04 13:53:03 | 29 minutes | 40 minutes        | 35.10 km/h | 3            |
| 104         | 5        | 3         | 3      | 2020-01-08 21:00:29 | 2020-01-08 21:10:57 | 10 minutes | 15 minutes        | 40.00 km/h | 1            |
| 101         | 6        | 3         |        | 2020-01-08 21:03:13 |                     |            |                   |            | 1            |
| 105         | 7        | 2         | 4      | 2020-01-08 21:20:29 | 2020-01-08 21:30:45 | 10 minutes | 25 minutes        | 60.00 km/h | 1            |
| 102         | 8        | 2         | 5      | 2020-01-09 23:54:33 | 2020-01-10 00:15:02 | 20 minutes | 15 minutes        | 93.60 km/h | 1            |
| 103         | 9        | 2         |        | 2020-01-10 11:22:59 |                     |            |                   |            | 1            |
| 104         | 10       | 1         | 5      | 2020-01-11 18:34:49 | 2020-01-11 18:50:20 | 16 minutes | 10 minutes        | 60.00 km/h | 2            |

---
**Query #10**

    -- 5. If a Meat Lovers pizza was $12 and Vegetarian $10 fixed prices with no cost for extras and each runner is paid $0.30 per kilometre traveled - how much money does Pizza Runner have left over after these deliveries?
    SELECT
    	SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 - 0.3*distance
            	 WHEN pn.pizza_name = 'Vegetarian' THEN 10 - 0.3*distance
            	 ELSE 0 END) AS money_made_with_delivery_fee
    FROM customer_orders co
    LEFT JOIN pizza_names pn ON co.pizza_id=pn.pizza_id 
    LEFT JOIN runner_orders ru ON co.order_id=ru.order_id
    WHERE ru.cancellation LIKE '';

| money_made_with_delivery_fee |
| ---------------------------- |
| 73.38                        |

---

[View on DB Fiddle](https://www.db-fiddle.com/f/7VcQKQwsS3CTkGRFG7vu98/65)
