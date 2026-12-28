#!/bin/bash
# Inside the container: the old name is gone; the new code runs against a stand-in.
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
old() { python -c 'from semantic_kernel import Kernel; Kernel().create_semantic_function' 2>&1 | tail -n 1; }
none() { python -c 'from app import OpenAIChatPromptExecutionSettings as S; S(reasoning_effort="none")' 2>&1 | grep 'Input should'; }

run "pip show semantic-kernel 2>/dev/null | grep -E '^(Name|Version)'" \
  bash -c "pip show semantic-kernel 2>/dev/null | grep -E '^(Name|Version)'"
run "python -c 'from semantic_kernel import Kernel; Kernel().create_semantic_function' 2>&1 | tail -n 1" old
# the name of the field; written out as name=value the linter takes it for a shell variable (paiml/bashrs#1511)
field=reasoning_effort
run "python -c 'from app import OpenAIChatPromptExecutionSettings as S; S(${field}=\"none\")' 2>&1 | grep 'Input should'" none
run 'python try.py' python try.py
