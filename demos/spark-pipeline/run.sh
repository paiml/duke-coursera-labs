#!/bin/sh
# Inside the container: set up Spark, run the pipeline, then ask the question. Every line after the setup is printed
# as it is typed, then run.
set -eu
cp -r /src /work
cd /work || exit 1
sh prepare.sh
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh
}
show 'spark-pipelines --conf spark.sql.catalogImplementation=hive run >run.log 2>&1'
show "grep -o 'Flow [a-z_.]* has COMPLETED\|Run is COMPLETED' run.log"
printf '\n'
show 'spark-sql --conf spark.sql.catalogImplementation=hive --conf spark.sql.cli.print.header=true -S -f query.sql 2>/dev/null'
