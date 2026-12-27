#!/bin/sh
# demo.sh clones main, as the film does. This runs the same counts in the checked-out copy, so that a change of
# count.sh or of the text it counts is seen before it reaches main.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
root="${here%/demos/cloud-shell}"
got="$(mktemp)"
want="$(mktemp)"
trap 'rm -f "${got}" "${want}"' EXIT
sed -n '/^\$ bash count\.sh$/,$p' "${here}/commands.out" >"${want}"
if [ ! -s "${want}" ]; then
  echo 'RED cloud-shell (no counts in commands.out to compare)'
  exit 1
fi

count() {
  printf '$ bash count.sh%s\n' "${1:+ $1}"
  bash "${here}/count.sh" "$@"
}
cd "${root}/labs/regex-search" || exit 1
{
  count
  count sea
} >"${got}"

# the planted case: one other number must be seen
if sed 's/180/181/' "${want}" | cmp -s - "${got}"; then
  echo 'RED cloud-shell (the planted wrong count was not seen)'
  exit 1
fi
if ! diff -u "${want}" "${got}"; then
  echo 'RED cloud-shell (the counts in the checked-out copy differ)'
  exit 1
fi
echo 'ok cloud-shell counts in the checked-out copy'
