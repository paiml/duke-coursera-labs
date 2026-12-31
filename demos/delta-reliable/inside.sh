#!/bin/sh
# Runs in the container: every line is printed as it is typed, then run.
set -eu
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh
}
show 'pip install -q --disable-pip-version-check --root-user-action=ignore deltalake==1.7.0 pyarrow==27.0.0'
show 'python demo.py'
