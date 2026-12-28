#!/bin/sh
# Inside the container: install Spark with pipelines, run the pipeline, then ask the question.
set -eu
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y openjdk-21-jre-headless procps >/dev/null 2>&1
pip install -q "pyspark[pipelines]==4.1.1" 2>/dev/null
cp -r /src /work
cd /work || exit 1
hive="spark.sql.catalogImplementation=hive"
printf '$ spark-pipelines run\n'
if ! spark-pipelines --conf "${hive}" run >run.log 2>&1; then
  tail -20 run.log >&2
  exit 1
fi
grep -o 'Flow spark_catalog\.default\.[a-z_]* has COMPLETED\|Run is COMPLETED' run.log | sed 's/spark_catalog\.default\.//'
printf '\n$ spark-sql -f query.sql\n'
spark-sql --conf "${hive}" --conf spark.sql.cli.print.header=true -S -f query.sql 2>/dev/null
