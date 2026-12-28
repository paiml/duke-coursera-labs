#!/bin/sh
# The two steps of the workflow, run here once for every Python version of its matrix: no account.
set -eu
cd "$(dirname "$0")" || exit 1
printf '$ python -m pip install -e . pytest==9.2.0\n'
printf '$ python -m pytest -q\n'
for tag in 3.11.18 3.12.16 3.13.18 3.14.11 3.15.3; do
  tar -cf - . | docker run --rm -i --network host -w /demo "python:${tag}-slim-bookworm" sh -c "tar -xf - && sh inside.sh"
done
