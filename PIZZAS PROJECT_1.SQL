CREATE DATABASE IF NOT EXISTS PIZAAS; 
USE PIZAAS;


SELECT * FROM pizza_types;
SELECT * FROM orders;
SELECT * FROM order_details;
SELECT * FROM pizzas;

 
-- Basic:
-- 1. Retrieve the total number of orders placed.
SELECT COUNT(ORDER_ID) AS TOTAL_ORDER
FROM ORDERS;

 

-- 2. Calculate the total revenue generated from pizza sales.
SELECT sum(price) AS revenue
FROM pizzas;
 

-- 3. Identify the highest-priced pizza.
SELECT pizza_id, price FROM pizzas
ORDER BY price DESC LIMIT 1;
 
-- 4. Identify the most common pizza size ordered.
SELECT size, count(*) AS order_count FROM pizzas p
GROUP BY size ORDER BY  order_count DESC LIMIT 1;

-- 5. List the top 5 most ordered pizza types along with their quantities.
SELECT od.quantity,p.pizza_type_id FROM pizzas p
JOIN  order_details od 
ON od.pizza_id = p.pizza_id
ORDER BY od.quantity DESC LIMIT 5;


-- Intermediate:
-- 6. Join the necessary tables to find the total quantity of each pizza category order.
SELECT pt.category,sum(od.quantity) AS total_quantity  
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY 1
ORDER BY total_quantity DESC;

-- 7. Determine the distribution of orders by hour of the day.
SELECT EXTRACT(HOUR FROM time) AS order_hour,
COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

-- 8. Join relevant tables to find the category-wise distribution of pizzas.
SELECT pt.category,p.pizza_type_id AS pizzas FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id;

-- 9. Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT DATE,round(AVG(order_id),2) AS avg_order_per_day FROM orders
GROUP BY DATE;

SELECT DATE,
    SUM(od.quantity) AS total_pizzas_ordered,
    AVG(SUM(od.quantity)) OVER () AS average_pizzas_per_day
FROM order_details od
JOIN orders o ON o.order_id = od.order_id
GROUP BY DATE
ORDER BY DATE;

-- 10. Determine the top 3 most ordered pizza types based on revenue.
SELECT pt.name AS pizza_type, SUM(od.quantity * p.price) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_revenue DESC LIMIT 3;


-- Advanced:
-- 11. Calculate the percentage contribution of each pizza type to total revenue.
SELECT pt.name AS pizza_type,
sum(od.quantity * p.price) AS pizza_revenue,
round(sum(od.quantity * p.price) * 100 / sum(sum(od.quantity * p.price)) OVER (),2)
AS percentage_contribution
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id 
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY percentage_contribution DESC;

-- 12. Analyze the cumulative revenue generated over time.
SELECT o.time,
SUM(od.quantity * p.price) AS daily_revenue,
round(SUM(SUM(od.quantity * p.price)) OVER (ORDER BY o.time),2) AS cumulative_revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY o.time
ORDER BY o.time;

-- 13. Determine the top 3 most ordered pizza types based on revenue for each pizza category.
SELECT pt.name AS pizza_type,category,
SUM(od.quantity * p.price) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY 1,2
ORDER BY total_revenue DESC
LIMIT 3;