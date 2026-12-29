#!/bin/sh
# A small declarative pipeline on open source Spark, then one query on its result. Needs Docker; no account.
set -eu
cd "$(dirname "$0")" || exit 1
docker run --rm -v "$(pwd):/src:ro" python:3.12.12-slim-trixie nice -n 19 sh /src/run.sh
