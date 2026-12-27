#!/bin/sh
# How far each answer that demo.sh printed is from the other label: with two labels, twice the score less one. Under the
# smallest allowed distance another processor could turn the label round, so the check is red.
# Run in a copy of this folder where demo.sh has run, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1
least=0.4

# too_close FILE : true when an answer in FILE is closer to the other label than the smallest allowed distance
too_close() { awk -v least="${least}" '/ -> / { if (2 * $NF - 1 < least) bad = 1 } END { exit !bad }' "$1"; }

printf 'A planted answer. -> POSITIVE 0.550\n' >planted.txt
if ! too_close planted.txt; then
  echo 'margins: the planted close answer was not seen' >&2
  exit 1
fi
found="$(grep -c ' -> ' out.txt)"
if [ "${found}" -ne 2 ]; then
  echo 'margins: not two answers' >&2
  exit 1
fi
if too_close out.txt; then
  echo 'margins: an answer is too close to the other label' >&2
  exit 1
fi
