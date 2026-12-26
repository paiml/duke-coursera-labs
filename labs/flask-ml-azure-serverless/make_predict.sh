#!/bin/sh
# Ask the service for a prediction. Use: ./make_predict.sh [url]
set -eu

URL="${1:-http://127.0.0.1:5000}"
echo "Url: ${URL}"

curl --silent --show-error \
  --header "Content-Type: application/json" \
  --data '{
    "CHAS": {"0": 0},
    "RM": {"0": 6.575},
    "TAX": {"0": 296.0},
    "PTRATIO": {"0": 15.3},
    "LSTAT": {"0": 4.98}
  }' \
  "${URL}/predict"
