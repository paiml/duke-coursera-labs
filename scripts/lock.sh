#!/bin/sh
# Write the lock files. Each lab gets the full list of packages with exact versions, for
# Python 3.8 to 3.11. A list with only the direct packages decays: that is what broke
# these labs before.
set -eu

lock() {
  uv pip compile --quiet --universal --python-version 3.8 --no-annotate --no-header "$@"
}

lock requirements-dev.in --output-file requirements-dev.txt
for list in labs/*/requirements.in; do
  lock "${list}" --constraints requirements-dev.txt --output-file "${list%.in}.txt"
done

# The notebooks run in two containers, so these lists are for one version of Python each.
stack() {
  uv pip compile --quiet --python-version "$2" --python-platform x86_64-manylinux_2_28 --no-annotate --no-header "checks/stacks/$1.in" --output-file "checks/stacks/$1.txt"
}
stack hosted 3.7
stack current 3.12
