#!/bin/sh
# Inside the container, in an empty folder: the lesson's commands, each with what it prints.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
verb=source
all_short() { make all 2>&1 | grep -E 'rated|passed'; }
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  case "${status}" in
    0) ;;
    *) printf '[exit %s]\n' "${status}" ;;
  esac
  printf '\n'
}

git config --global --add safe.directory /workspaces/scaffold
git init -q -b main .
printf '__pycache__/\n*.py[cod]\n.coverage\n.pytest_cache/\n' > .gitignore
printf '# scaffold\n' > README.md

run 'touch Makefile requirements.txt hello.py test_hello.py' touch Makefile requirements.txt hello.py test_hello.py
run 'python -m venv ~/.scaffold' python -m venv /home/vscode/.scaffold
printf '$ %s ~/.scaffold/bin/activate\n' "${verb}"
# shellcheck disable=SC1091
. "${HOME}/.scaffold/bin/activate"
printf '\n'
run 'which python' which python
cp "${files}/Makefile" "${files}/requirements.txt" .
run 'make install' make install
cp "${files}/hello.messy.py" hello.py
run 'python hello.py' python hello.py
run 'make lint' make lint
cp "${files}/hello.py" hello.py
run 'make lint' make lint
run 'make format' make format
run 'cat hello.py' cat hello.py
cp "${files}/test_hello.py" .
run 'make test' make test
cp "${files}/test_hello.wrong.py" test_hello.py
run 'make test' env PYTEST_ADDOPTS='--no-header --tb=short --cov-report=' make test
cp "${files}/test_hello.py" test_hello.py
run 'make all | grep -E "rated|passed"' all_short
run 'git add Makefile requirements.txt hello.py test_hello.py' git add Makefile requirements.txt hello.py test_hello.py
run 'git status --short' git status --short
