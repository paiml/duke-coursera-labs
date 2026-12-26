#!/bin/sh
# Build the image and run the service on port 5000.
set -eu

docker build --tag "loadtest:v1" .
docker run --rm --publish "5000:5000" "loadtest:v1"
