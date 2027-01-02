# Your own RStudio, the computing in Databricks. Not run by the tests: it needs a workspace.
# ~/.Renviron (never in git):
#   DATABRICKS_HOST=https://<your-workspace-address>
#   DATABRICKS_TOKEN=<your token>
# Once: install.packages(c("sparklyr", "pysparklyr", "dplyr")); pysparklyr::install_databricks(version = "17.3")
library(sparklyr)
library(dplyr)

sc <- spark_connect(method = "databricks_connect", serverless = TRUE, version = "17.3")

trips <- tbl(sc, dbplyr::in_catalog("samples", "nyctaxi", "trips"))
trips |>
  filter(trip_distance > 5) |>
  group_by(pickup_zip) |>
  summarise(rides = n(), mean_fare = mean(fare_amount, na.rm = TRUE)) |>
  arrange(desc(rides)) |>
  collect()

spark_disconnect(sc)
