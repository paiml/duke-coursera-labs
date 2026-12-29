# Two steps of the pipeline: read the file as it is, then keep the rows that make sense.
from pyspark import pipelines as dp
from pyspark.sql import SparkSession

spark = SparkSession.active()


@dp.materialized_view
def diamonds_raw():
    return spark.read.csv("/work/diamonds.csv", header=True, inferSchema=True)


@dp.materialized_view
def diamonds_clean():
    return spark.read.table("diamonds_raw").where("price > 0 AND carat > 0")
