#!/bin/sh
# Runs inside the container: the review, the harm, the fix, the tests and the change count.
set -u
export PYTHONDONTWRITEBYTECODE=1 NO_COLOR=1
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show 'ruff check --no-cache --select S602,SIM115 --output-format concise app.py'
show "bandit -q -f custom --msg-template '{line}: {test_id} {severity} {msg}' app.py"
show "python -c 'import app; print(app.list_folder(\".; echo INJECTED\"), end=\"\")' | tail -n 1"
show "python -c 'import fixed; fixed.list_folder(\".; echo INJECTED\")' 2>&1 | tail -n 1"
show 'ruff check --no-cache --select S602,SIM115 --output-format concise fixed.py'
show 'pytest -q -p no:cacheprovider --cov=fixed --cov-report=term test_fixed.py | grep -E "^(fixed|TOTAL)|passed|failed" | sed "s/ in [0-9.]*s//"'

# how often did each file change between two releases of a real project? files that change often are
# good places to look at first
work="$(mktemp -d)"
trap 'rm -rf "${work:?}" || exit 1' EXIT
git -c advice.detachedHead=false clone -q https://github.com/pallets/click.git "${work}/click"
cd "${work}/click" || exit 1
printf '$ git clone https://github.com/pallets/click.git && cd click\n\n'
show 'git log --format= --name-only 8.1.0..8.2.0 -- src | grep . | sort | uniq -c | sort -rn | head -n 5'
