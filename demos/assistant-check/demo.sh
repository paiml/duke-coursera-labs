#!/bin/sh
# One task, one test: run it against a first answer and against the answer to keep.
set -eu
cd "$(dirname "$0")" || exit 1
docker run --rm -v "$(pwd):/src:ro" python:3.14.11-slim-trixie sh -c '
  cp -r /src /work && cd /work && pip install -q -r requirements.txt 2>/dev/null
  run() { printf "\$ %s\n" "$*"; "$@" || true; printf "\n"; }
  run cat task.txt
  printf "\$ ANSWER=one_call pytest -q --tb=line\n"
  ANSWER=one_call pytest -q --tb=line -p no:cacheprovider || true
  printf "\n\$ ANSWER=all_pages pytest -q\n"
  ANSWER=all_pages pytest -q -p no:cacheprovider
  printf "\n"
  run ruff check .
'
