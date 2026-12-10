-- A. Customer Journey
-- Create a join to facilitate the analysis
SELECT 
	sub.*,
    pl.plan_name,
    pl.price
FROM subscriptions sub
LEFT JOIN plans pl ON pl.plan_id = sub.plan_id
WHERE customer_id IN ('1','2','11','13','15','16','18','19')
ORDER by customer_id, start_date;
