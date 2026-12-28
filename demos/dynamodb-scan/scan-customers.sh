#!/bin/sh
# This script scans the DynamoDB table "customers" and prints each customer's name and city.
set -eu
# "name" is a reserved word in DynamoDB, so the query calls it #n
aws dynamodb scan --table-name customers \
  --projection-expression '#n, city' \
  --expression-attribute-names '{"#n": "name"}' \
  --query 'Items[].[name.S, city.S]' --output text | sort
