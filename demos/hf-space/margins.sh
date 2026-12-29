#!/bin/sh
# margins.out holds the smallest distance that margins.py measured while demo.sh ran. Under the smallest allowed
# distance the processor of a machine can turn the words round, so the check is red. margins.tsv holds what was
# measured when the text was chosen. Run in a copy of this folder where demo.sh has run, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1
least=0.4

# far VALUE : true when VALUE is a number and at least the smallest allowed distance
far() { awk -v d="$1" -v least="${least}" 'BEGIN { exit !(d ~ /^[0-9]+\.[0-9]+$/ && d + 0 >= least) }'; }

if far 0.030; then
  echo 'margins: the planted close answer was not seen' >&2
  exit 1
fi
measured="$(cat margins.out)"
recorded="$(awk '$1 == "text.txt" { print $2 }' margins.tsv)"
if [ -z "${recorded}" ]; then
  echo 'margins: RED text.txt has no row in margins.tsv' >&2
  exit 1
fi
if ! far "${measured}"; then
  echo "margins: RED text.txt ${measured}, under ${least}" >&2
  exit 1
fi
echo "margins: text.txt ${measured} (recorded ${recorded}, at least ${least})"
