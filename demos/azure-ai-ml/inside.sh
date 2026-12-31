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
show 'cat job.yml'
show 'python check.py'
show 'python build.py'
# submit.py needs a workspace; here it is only compiled
show 'python -m py_compile submit.py'
# the old package of the open datasets, tried in its own environment
show 'python -m venv /opt/old'
show "PIP_CONSTRAINT=\$PWD/old-versions.txt /opt/old/bin/pip install azureml-opendatasets==1.62.0 2>&1 | grep -E 'Collecting pandas|ModuleNotFoundError'"
