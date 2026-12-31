#!/bin/sh
# Install and run Apache Airflow 3.4.1 in a pinned Python container.
set -eu
cd "$(dirname "$0")" || exit 1
tar -cf - . | docker run --rm -i --network host -w /demo python:3.12.16-bookworm sh -c 'tar -xf - && sh inside.sh'
