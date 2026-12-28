#!/bin/sh
# Inside the container, in an empty folder: the lesson's commands, each with what it prints.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
verb=source

# run SHOWN COMMAND... : the line a learner types, what it prints, and how it ended
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  printf '[exit %s]\n\n' "${status}"
}

git config --global --add safe.directory /workspaces/scaffold
git init -q -b main .
# what GitHub puts into the new repository
printf '__pycache__/\n*.py[cod]\n.coverage\n.pytest_cache/\n' > .gitignore
printf '# scaffold\n' > README.md

run 'touch Makefile requirements.txt hello.py test_hello.py' touch Makefile requirements.txt hello.py test_hello.py
run 'python -m venv ~/.scaffold' python -m venv /home/vscode/.scaffold
# run by hand here: the next commands need the environment in this shell
printf '$ %s ~/.scaffold/bin/activate\n' "${verb}"
# shellcheck disable=SC1091
. "${HOME}/.scaffold/bin/activate"
printf '[exit 0]\n\n'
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
run 'make test' make test
cp "${files}/test_hello.py" test_hello.py
run 'make all' make all
run 'git add Makefile requirements.txt hello.py test_hello.py' git add Makefile requirements.txt hello.py test_hello.py
run 'git status --short' git status --short
