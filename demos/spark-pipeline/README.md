# One question, one small pipeline

Question: which cut of diamond has the highest average price? `diamonds.csv` is a small made-up table.
`transformations/` holds the pipeline, `query.sql` the question. `sh demo.sh` runs both on open source
Spark (Docker, no account). `query.py` sends the same query to a Databricks SQL warehouse; it needs an
account and is not run by the tests.
