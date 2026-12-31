-- The last step: the answer to the question, as a table.
CREATE MATERIALIZED VIEW price_by_cut AS
SELECT cut, count(*) AS diamonds, round(avg(price)) AS average_price
FROM diamonds_clean
GROUP BY cut;
