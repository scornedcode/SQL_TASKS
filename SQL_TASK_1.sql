--task1

SELECT 	c.name,count(fc.film_id)
FROM 	film_category fc
JOIN 	category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY count(fc.film_id) DESC 

--task2

SELECT 	a.first_name,
		a.last_name,
		count(r.rental_id) AS r_count
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film f ON fa.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY a.first_name, a.last_name 
ORDER BY r_count  DESC 
LIMIT 10 

--task3

SELECT 	c.name,
		sum(p.amount) AS revenue
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id
GROUP BY c.name 
ORDER BY revenue DESC 
LIMIT 1;

--task3 with MAX

SELECT 	c.name, 
		SUM(p.amount) AS revenue
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
GROUP BY c.name
HAVING SUM(p.amount) = (
    SELECT MAX(sub.total_revenue)
    FROM (
        SELECT sum(p2.amount) AS total_revenue
        FROM category c2
        JOIN film_category fc2 ON c2.category_id = fc2.category_id
        JOIN film f2 ON fc2.film_id = f2.film_id
        JOIN inventory i2 ON f2.film_id = i2.film_id
        JOIN rental r2 ON i2.inventory_id = r2.inventory_id
        JOIN payment p2 ON r2.rental_id = p2.rental_id
        GROUP BY c2.name
    ) AS sub
)
ORDER BY revenue DESC;

--task4

SELECT f.title
FROM film f 
WHERE NOT EXISTS (
	SELECT * 
	FROM inventory i 
	WHERE f.film_id = i.film_id 
)

--task5

SELECT first_name, last_name, appearance_count
FROM (
  SELECT a.first_name, a.last_name, COUNT(*) AS appearance_count,
         DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS num_rank
  FROM actor AS a
  JOIN film_actor fa ON a.actor_id = fa.actor_id
  JOIN film f ON fa.film_id = f.film_id
  JOIN film_category fc ON f.film_id = fc.film_id
  JOIN category c ON fc.category_id = c.category_id
  WHERE c.name = 'Children'
  GROUP BY a.actor_id
) AS t1
WHERE num_rank <= 3

--task6

SELECT c.city, SUM(CASE WHEN cus.active=1 THEN 1 ELSE 0 END) AS active, SUM(CASE WHEN cus.active=0 THEN 1 ELSE 0 END) AS non_active
FROM customer AS cus
JOIN address AS a ON a.address_id=cus.address_id
JOIN city AS c ON c.city_id=a.city_id
GROUP BY c.city
ORDER BY non_active DESC;

--task7

WITH A_cities AS (
    SELECT
        cat.name AS category_name,
        SUM(f.rental_duration * 24) AS total_rental_hours
    FROM category cat
    JOIN film_category fc ON cat.category_id = fc.category_id
    JOIN film f ON f.film_id = fc.film_id
    JOIN inventory i ON i.film_id = f.film_id
    JOIN rental r ON r.inventory_id = i.inventory_id
    JOIN customer cus ON cus.customer_id = r.customer_id
    JOIN address a ON a.address_id = cus.address_id
    JOIN city c ON c.city_id = a.city_id
    WHERE c.city LIKE 'A%' 
    GROUP BY cat.name
),
dash_cities AS (
    SELECT
        cat.name AS category_name,
        SUM(f.rental_duration * 24) AS total_rental_hours
    FROM category cat
    JOIN film_category fc ON cat.category_id = fc.category_id
    JOIN film f ON f.film_id = fc.film_id
    JOIN inventory i ON i.film_id = f.film_id
    JOIN rental r ON r.inventory_id = i.inventory_id
    JOIN customer cus ON cus.customer_id = r.customer_id
    JOIN address a ON a.address_id = cus.address_id
    JOIN city c ON c.city_id = a.city_id
    WHERE c.city LIKE '%-%'
    GROUP BY cat.name
)
(
    SELECT category_name, total_rental_hours
    FROM A_cities
    WHERE total_rental_hours = (SELECT MAX(total_rental_hours) FROM A_cities)
)
UNION ALL
(
    SELECT category_name, total_rental_hours
    FROM dash_cities
    WHERE total_rental_hours = (SELECT MAX(total_rental_hours) FROM dash_cities)
);
