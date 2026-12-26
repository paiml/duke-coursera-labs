#!/bin/sh
# Each test that a contract bound must exist. A contract without a test proves nothing.
set -eu

count=0
for contract in contracts/*-v1.yaml; do
  bound="$(sed -n 's/^  test: python3 -m pytest //p' "${contract}")"
  if [ -z "${bound}" ]; then
    echo "no falsifier in ${contract}" >&2
    exit 1
  fi
  for name in ${bound}; do
    file="${name%%::*}"
    test="${name##*::}"
    if ! grep -q "^def ${test}(" "${file}"; then
      echo "${contract} bound a test that does not exist: ${name}" >&2
      exit 1
    fi
    count=$((count + 1))
  done
done
echo "ok ${count} falsifiers are bound to tests"
