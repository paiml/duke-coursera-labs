#!/bin/sh
# The read that the film of this lesson shows, on Spark on your own machine (needs Java 17 or newer).
# The upload to a volume needs a Databricks workspace and is not run here.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q pyspark==4.1.1 >&2
export SPARK_LOCAL_IP=127.0.0.1
printf '$ cat visits.csv\n'
cat visits.csv
printf '$ python read_volume.py .\n'
.venv/bin/python read_volume.py "${PWD}"
