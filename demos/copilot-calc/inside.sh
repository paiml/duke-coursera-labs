#!/bin/sh
# Runs in the container: every line is printed as it is typed, then run.
set -eu
export PYTEST_ADDOPTS='-p no:cacheprovider --no-header'
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
}
show 'pip install -q --disable-pip-version-check --root-user-action=ignore click==8.1.8 pytest==9.2.0'
show 'python calc.py add 2 2'
show 'python calc.py subtract 6 2'
show 'pytest -q test_calc.py'
