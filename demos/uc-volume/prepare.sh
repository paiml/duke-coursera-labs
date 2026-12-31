#!/bin/sh
# Setup that a film does not show, for a recording in a bare Python image: Java 17, Spark and pandas.
set -eu
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y openjdk-17-jre-headless >/dev/null 2>&1
pip install -q pyspark==4.1.1 pandas==2.3.3 2>/dev/null
