#!/bin/bash
# Inside the container: the lesson's commands, each with what it prints.
set -eu
cd /work || exit 1
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | bash 2>&1
  printf '\n'
}
show 'pip install -q --no-cache-dir -r requirements.txt'
show "python -c 'import azure.ai.ml; print(azure.ai.ml.__version__)'"
show 'python connect.py'
show 'cat data.yml'
show 'python load_holidays.py'
show 'python src/count.py --data data'
