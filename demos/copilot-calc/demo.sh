#!/bin/sh
# Run the code of the lesson: the same loop in two languages, the calculator and its tests.
set -eu
cd "$(dirname "$0")" || exit 1
docker run --rm -v "$(pwd):/src:ro" python:3.14.11-slim-trixie sh -c '
  cp -r /src /work && cd /work && pip install -q -r requirements.txt 2>/dev/null
  run() { printf "\$ %s\n" "$*"; "$@"; printf "\n"; }
  run sh loops.sh
  run python loops.py
  run python calc.py --help
  run python calc.py add 2 2
  run python calc.py subtract 6 2
  run pytest -q -p no:cacheprovider
'
