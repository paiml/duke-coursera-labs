#!/bin/sh
# Runs in the container: every line is printed as it is typed, then run. run.py types steps.py into a Python console.
set -eu
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
}
show 'pip install -q --disable-pip-version-check --root-user-action=ignore pandas==3.1.2'
show "python -c 'import pandas; print(\"pandas\", pandas.__version__)'"
show 'python run.py'
