#!/bin/sh
# Make the table and put four made-up customers into it.
set -eu
aws dynamodb create-table --table-name customers \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST >/dev/null
aws dynamodb wait table-exists --table-name customers
put() {
  aws dynamodb put-item --table-name customers \
    --item "{\"id\": {\"S\": \"$1\"}, \"name\": {\"S\": \"$2\"}, \"city\": {\"S\": \"$3\"}}"
}
put 1 Ada Lisbon
put 2 Grace Boston
put 3 Linus Helsinki
put 4 Alan Lisbon
