#!/bin/sh
# How many customers live in Lisbon, and how many items did the scan read to find out?
set -eu
aws dynamodb scan --table-name customers \
  --filter-expression 'city = :c' \
  --expression-attribute-values file://lisbon.json \
  --select COUNT --query '[Count, ScannedCount]' --output text
