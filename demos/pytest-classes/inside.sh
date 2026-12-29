#!/bin/sh
# Runs in the container: three tests that pass, then the old method name, which must fail.
set -eu
pip install -q --disable-pip-version-check --root-user-action=ignore pytest==9.2.0
run() { echo "\$ pytest $*"; pytest -p no:cacheprovider --no-header "$@"; }
run -v -s test_classes.py
if run -q --tb=line old_names.py; then
  echo "the old name must fail" >&2
  exit 1
fi
