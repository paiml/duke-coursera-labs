#!/bin/sh
# Run each demo's commands again and compare what they print with its commands.out, which is what the lesson film shows.
# A demo is a folder demos/NAME/ with a demo.sh. One that cannot run here is red, never skipped.
# What differs on every run (a new id, a time) is left out by the demo's own leave-out.sed, which says what and why.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# compared FILE RULES : the text of FILE as it is compared
compared() {
  if [ -f "$2" ]; then sed -f "$2" "$1"; else cat "$1"; fi
}

red=0
for demo in "${here}"/*/demo.sh; do
  dir="${demo%/demo.sh}"
  name="${dir##*/}"
  # a fresh copy, without the expected output
  mkdir -p "${work}/${name}"
  tar -C "${dir}" --exclude=./commands.out -cf - . | tar -xf - -C "${work}/${name}"
  ran=failed
  if sh "${work}/${name}/demo.sh" > "${work}/${name}.new"; then
    ran=ok
  fi
  compared "${dir}/commands.out" "${dir}/leave-out.sed" > "${work}/${name}.want"
  compared "${work}/${name}.new" "${dir}/leave-out.sed" > "${work}/${name}.got"
  if diff -u "${work}/${name}.want" "${work}/${name}.got" && [ "${ran}" = ok ]; then
    echo "ok ${name}"
  else
    echo "RED ${name} (demo.sh ${ran})"
    red=1
  fi
done
exit "${red}"
