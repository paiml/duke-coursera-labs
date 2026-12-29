#!/bin/sh
# Runs in the container: every line is printed as it is typed, then run. Three tests pass, the old method name
# fails, and one typed edit repairs it.
set -eu
export PYTEST_ADDOPTS='-p no:cacheprovider --no-header'
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
}
show 'pip install -q --disable-pip-version-check --root-user-action=ignore pytest==9.2.0'
show 'pytest -v test_classes.py'
show 'pytest -v -s -k Stack test_classes.py'
show 'pytest -v -s -k Report test_classes.py'
if show 'pytest -q --tb=line old_names.py'; then
  echo "the old name must fail" >&2
  exit 1
fi
show "sed -i 's/def setup(self):/def setup_method(self):/' old_names.py"
show 'pytest -q old_names.py'
