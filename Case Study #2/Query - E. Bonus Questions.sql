-- E. Bonus Questions: If Danny wants to expand his range of pizzas - how would this impact the existing data design? Write an INSERT statement to demonstrate what would happen if a new Supreme pizza with all the toppings was added to the Pizza Runner menu?
INSERT INTO pizza_names (pizza_id, pizza_name)
VALUES (3, 'Supreme');

INSERT INTO pizza_recipes (pizza_id, toppings)
VALUES (
    3, 
    (SELECT STRING_AGG(topping_id::VARCHAR, ', ' ORDER BY topping_id) FROM pizza_toppings)
);

SELECT * 
FROM pizza_names;

SELECT * 
FROM pizza_recipes;
