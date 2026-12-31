#!/bin/sh
# The Airflow lessons (install, introduction, backfill) in a pinned container: no account, no cloud.
# The image is built with the host network; the demo runs with no network at all.
set -eu
cd "$(dirname "$0")" || exit 1
image=airflow-backfill-demo:3.4.1
docker build -q --network host -t "${image}" . >/dev/null
docker run --rm --network none "${image}" sh /demo/inside.sh
