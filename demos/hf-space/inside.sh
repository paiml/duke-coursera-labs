#!/bin/bash
# Inside the container: what the old Space did, and the new one.
set -eu
cd /work || exit 1
pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check \
  --extra-index-url https://download.pytorch.org/whl/cpu \
  "torch==2.13.0+cpu" transformers==5.27.1 gradio==6.34.0 spaces==0.53.0 >&2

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
# only the last line of what the old task prints
old() { python old.py 2>&1 | tail -n 1; }

run "python -c 'import transformers; print(transformers.__version__)'" \
  python -c 'import transformers; print(transformers.__version__)'
run 'python old.py 2>&1 | tail -n 1' old
run 'python ask.py' python ask.py

# not shown: how sure the model was; demo.sh takes this line out of the output and keeps it for margins.sh
margin="$(python margins.py)"
printf 'margin %s\n' "${margin}"
