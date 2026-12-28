#!/bin/bash
# Inside the container: the lesson's commands, each with what it prints.
set -eu
cd /work || exit 1
pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check -r requirements.txt

# run SHOWN COMMAND... : the line a learner types, what it prints, and a failure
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

run "python -c 'import azure.ai.ml; print(azure.ai.ml.__version__)'" \
  python -c 'import azure.ai.ml; print(azure.ai.ml.__version__)'
run 'python connect.py' python connect.py
run 'python load_holidays.py' python load_holidays.py
run 'python src/count.py --data data' python src/count.py --data data
run 'python check.py' python check.py
run 'python build.py' python build.py
# submit.py needs a workspace; here it is only compiled
run 'python -m py_compile submit.py' python -m py_compile submit.py
# the old package of the open datasets, tried in its own environment
old_install() {
  old="$(mktemp -d)"
  python -m venv "${old}"
  "${old}/bin/pip" install --disable-pip-version-check azureml-opendatasets==1.62.0 2>&1 |
    grep -E 'Collecting pandas|ModuleNotFoundError'
}
run "pip install azureml-opendatasets==1.62.0 2>&1 | grep -E 'Collecting pandas|ModuleNotFoundError'" old_install
