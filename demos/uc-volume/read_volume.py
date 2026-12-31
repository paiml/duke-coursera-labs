"""Read a CSV file by its path and save it again as Parquet.

In a Databricks notebook the path starts with /Volumes/workspace/default/files and spark is already there.
On your own machine the path is the folder of this file, and Spark runs locally.
"""

import sys

from pyspark.sql import SparkSession

# a notebook starts with "-f FILE" among its arguments: only a single argument is a folder
folder = sys.argv[1] if len(sys.argv) == 2 else "/Volumes/workspace/default/files"

spark = SparkSession.builder.getOrCreate()
spark.sparkContext.setLogLevel("ERROR")

visits = spark.read.csv(f"{folder}/visits.csv", header=True, inferSchema=True)
visits.printSchema()
visits.groupBy("city").sum("visits").orderBy("city").show()

visits.write.mode("overwrite").parquet(f"{folder}/visits_parquet", compression="gzip")
print("rows read back:", spark.read.parquet(f"{folder}/visits_parquet").count())
