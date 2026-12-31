-- The same file read with SQL: Spark takes the column names from the first line.
CREATE TEMPORARY VIEW visits USING csv OPTIONS (path 'visits.csv', header 'true', inferSchema 'true');
SELECT city, sum(visits) AS visits FROM visits GROUP BY city ORDER BY city;
