# What happens to dplyr code on a Spark connection: it becomes SQL, and the cluster runs it.
# simulate_spark_sql() writes the SQL without any connection, so this runs on your own machine.
suppressPackageStartupMessages({
  library(dplyr)
  library(dbplyr)
})

trips <- lazy_frame(pickup_zip = 1L, trip_distance = 1, fare_amount = 1, con = simulate_spark_sql())

by_zip <- trips |>
  filter(trip_distance > 5) |>
  group_by(pickup_zip) |>
  summarise(rides = n(), mean_fare = mean(fare_amount, na.rm = TRUE)) |>
  arrange(desc(rides))

show_query(by_zip)
