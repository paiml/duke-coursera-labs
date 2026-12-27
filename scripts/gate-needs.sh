#!/bin/sh
# Every job of ci.yml must stand in the needs of the gate job: the gate is the one required check, so a job it does not
# need can fail without stopping a merge. Red too when the gate or its needs list cannot be read.
set -eu

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# the planted case: a job beside the needed one, which the gate does not need, must be named
printf 'jobs:\n  built:\n    runs-on: x\n  left-out: # planted\n  gate:\n    needs: [built]\n' > "${work}/planted.yml"
seen="$(awk -f "${here}/gate-needs.awk" "${work}/planted.yml")"
if [ "${seen}" != left-out ]; then
  echo "RED (the planted missing job was not seen: ${seen})"
  exit 1
fi

seen="$(awk -f "${here}/gate-needs.awk" "${here}/../.github/workflows/ci.yml")"
if [ -n "${seen}" ]; then
  echo "RED: not in the needs of the gate job: ${seen}"
  exit 1
fi
echo "ok the gate job needs every job"
