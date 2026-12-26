#!/bin/sh
# Ask the served model for a rating. Use: ./serve/ask.sh [url]
set -eu

URL="${1:-http://127.0.0.1:5001}"

curl --silent --show-error \
  --header "Content-Type: application/json" \
  --data "@$(dirname "$0")/wine.json" \
  "${URL}/invocations"
