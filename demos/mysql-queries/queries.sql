SHOW DATABASES;
USE sakila;
pager pr -2 -t -w 78
SHOW TABLES;
pager cut -c1-60
DESCRIBE actor;
nopager
SELECT actor_id, first_name, last_name FROM actor LIMIT 5;
SELECT COUNT(*) FROM film;
SELECT title, rental_rate, first_name, last_name FROM film JOIN film_actor USING (film_id) JOIN actor USING (actor_id) ORDER BY title, last_name LIMIT 5;
SELECT title, name AS language FROM film JOIN language USING (language_id) ORDER BY title LIMIT 3;
SELECT rating, COUNT(*) AS films FROM film GROUP BY rating ORDER BY films DESC;
exit
