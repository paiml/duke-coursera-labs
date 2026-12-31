#!/bin/sh
# The read that the film of this lesson shows, on Spark on your own machine (needs Java 17), then the same file
# read with pandas and with SQL. The upload to a volume needs a Databricks workspace and is not run here.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q pyspark==4.1.1 pandas==2.3.3 >&2
export PATH="${PWD}/.venv/bin:${PATH}" SPARK_LOCAL_IP=127.0.0.1
# Spark 4.1 does not start on the newest Java; a GitHub runner says here where its Java 17 is.
if [ -n "${JAVA_HOME_17_X64:-}" ]; then
  export JAVA_HOME="${JAVA_HOME_17_X64:-}"
fi
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh
}
show 'cat visits.csv'
show 'cat read_volume.py'
# Spark writes its start-up notices to the error stream; the typed lines leave that stream out
show 'python read_volume.py . 2>/dev/null'
show "python -c 'import pandas as pd; print(pd.read_csv(\"visits.csv\"))'"
show 'cat visits.sql'
show 'spark-sql --conf spark.sql.cli.print.header=true -S -f visits.sql 2>/dev/null'
