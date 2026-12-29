#!/bin/sh
# Setup that a film does not show: Java, procps and Spark with pipelines, and the table where the pipeline reads it.
set -eu
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y openjdk-21-jre-headless procps >/dev/null 2>&1
pip install -q "pyspark[pipelines]==4.1.1" 2>/dev/null
if [ "$(pwd)" != /work ]; then
  mkdir -p /work
  cp diamonds.csv /work/
fi
