# 💻 Case Study #4 - A. Customer Nodes Exploration

**1. How many unique nodes are there on the Data Bank system?**

    SELECT
    	COUNT(DISTINCT node_id)
    FROM customer_nodes;

| count |
| ----- |
| 5     |

There are five unique nodes in the Data Bank system.

---
**2. What is the number of nodes per region?**

    SELECT
    	re.region_name,
    	COUNT(DISTINCT cn.node_id)
    FROM customer_nodes cn
    LEFT JOIN regions re ON cn.region_id=re.region_id
    GROUP BY re.region_name
    ORDER BY re.region_name;

| region_name | count |
| ----------- | ----- |
| Africa      | 5     |
| America     | 5     |
| Asia        | 5     |
| Australia   | 5     |
| Europe      | 5     |

Each of the five regions contains all five distinct nodes.

---
**3. How many customers are allocated to each region?**

    SELECT
    	re.region_name,
    	COUNT(cn.customer_id)
    FROM customer_nodes cn
    LEFT JOIN regions re ON cn.region_id=re.region_id
    GROUP BY re.region_name
    ORDER BY re.region_name;

| region_name | count |
| ----------- | ----- |
| Africa      | 714   |
| America     | 735   |
| Asia        | 665   |
| Australia   | 770   |
| Europe      | 616   |

Despite being the smallest region, Australia is the region with the highest number of customers.

---
**4. How many days on average are customers reallocated to a different node?**

    SELECT 
        ROUND(AVG(end_date - start_date), 1) AS avg_reallocation_days
    FROM customer_nodes
    WHERE end_date != '9999-12-31';

| avg_reallocation_days |
| --------------------- |
| 14.6                  |

On average, customers are reallocated to a different node every two weeks.

---
**5. What is the median, 80th and 95th percentile for this same reallocation days metric for each region?**
    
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

| region_name | median | percentile_80th | percentile_95th |
| ----------- | ------ | --------------- | --------------- |
| Africa      | 15.0   | 24.0            | 28.0            |
| America     | 15.0   | 23.0            | 28.0            |
| Asia        | 15.0   | 23.0            | 28.0            |
| Australia   | 15.0   | 23.0            | 28.0            |
| Europe      | 15.0   | 24.0            | 28.0            |

The median and percentile values are nearly identical across all regions. 
