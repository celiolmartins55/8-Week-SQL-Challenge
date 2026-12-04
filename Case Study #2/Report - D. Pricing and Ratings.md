# 💵 Case Study #2 - D. Pricing and Ratings

### Following the `Data Cleaning` phase, the case study advances to the fourth analytical area: Pricing and Ratings.

---

**1. If a Meat Lovers pizza costs $12 and Vegetarian costs $10 and there were no charges for changes - how much money has Pizza Runner made so far if there are no delivery fees?**

    SELECT
    	'$'||ROUND(SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 
                            WHEN pn.pizza_name = 'Vegetarian' THEN 10 
                            ELSE 0 END),2) AS money_made
    FROM customer_orders co
    LEFT JOIN pizza_names pn ON co.pizza_id=pn.pizza_id 
    LEFT JOIN runner_orders ru ON co.order_id=ru.order_id
    WHERE ru.cancellation LIKE '';

| money_made |
| ---------- |
| $138.00    |

After filtering out cancellations, Pizza Runner recorded a total money of $138.00.

---
**2. What if there was an additional $1 charge for any pizza extras? - Add cheese is $1 extra**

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
    	'$'||ROUND(SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 + extras_count
                            WHEN pn.pizza_name = 'Vegetarian' THEN 10 + extras_count
                            ELSE 0 END),2) AS money_made
    FROM two_cte tc
    LEFT JOIN pizza_names pn ON tc.pizza_id=pn.pizza_id
    LEFT JOIN runner_orders ru ON tc.order_id=ru.order_id
    WHERE ru.cancellation LIKE '';

| money_made |
| ---------- |
| $142.00    |

After the additional charge for each extra, the amount increased by $4.

---
**3. The Pizza Runner team now wants to add an additional ratings system that allows customers to rate their runner, how would you design an additional table for this new dataset - generate a schema for this new table and insert your own data for ratings for each successful customer order between 1 to 5.**
    
    CREATE TABLE runner_ratings (
      "order_id" INTEGER,
      "rating" CHAR(1)
    );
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

I based the ratings on the delivery times.

---
**4. Using your newly generated table - can you join all of the information together to form a table which has the following information for successful deliveries?** 
- customer_id
- order_id
- runner_id
- rating
- order_time
- pickup_time
- Time between order and pickup
- Delivery duration
- Average speed
- Total number of pizzas

```
    SELECT
    	co.customer_id,
        co.order_id,
        ru.runner_id,
        rr.rating,
        co.order_time,
        COALESCE(ru.pickup_time::VARCHAR,'') AS pickup_time,
        COALESCE(ROUND(EXTRACT(EPOCH FROM (ru.pickup_time-co.order_time)/60)::NUMERIC,0) || ' minutes','')  AS long_order,
        COALESCE(ru.duration::VARCHAR||' minutes','') AS Delivery_duration,
        COALESCE(ROUND((ru.distance/ (ru.duration::numeric/60)),2)::VARCHAR||' km/h','') AS avg_speed,
        COUNT(co.order_id) AS totaL_pizzas
    FROM customer_orders co 
    LEFT JOIN runner_orders ru ON co.order_id=ru.order_id
    LEFT JOIN runner_ratings rr ON co.order_id=rr.order_id
    GROUP BY co.order_id, co.customer_id, ru.runner_id, rr.rating, co.order_time, ru.pickup_time, ru.duration, avg_speed;
```

| customer_id | order_id | runner_id | rating | order_time          | pickup_time         | long_order | delivery_duration | avg_speed  | total_pizzas |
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

**5. If a Meat Lovers pizza was $12 and Vegetarian $10 fixed prices with no cost for extras and each runner is paid $0.30 per kilometre traveled - how much money does Pizza Runner have left over after these deliveries?**

    WITH cte_five AS (
      SELECT
          co.order_id,
          SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12
                   WHEN pn.pizza_name = 'Vegetarian' THEN 10
                   eLSE 0 END) AS money_order
      FROM customer_orders co
      LEFT JOIN pizza_names pn ON co.pizza_id=pn.pizza_id
      GROUP BY co.order_id
    )
    
    SELECT
    	'$'||ROUND(SUM(cf.money_order-0.3*distance),2) AS money_made_with_delivery_fee
    FROM cte_five cf
    LEFT JOIN runner_orders ru ON cf.order_id=ru.order_id
    WHERE ru.cancellation LIKE '';

| money_made_with_delivery_fee |
| ---------------------------- |
| $94.44                       |

The total amount decreased by $43.56 due to the delivery fee.





