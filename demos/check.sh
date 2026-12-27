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

# the planted case: an empty commands.out beside a demo that only prints an error must be red
if [ "$#" = 0 ]; then
  mkdir -p "${work}/planted/empty"
  : > "${work}/planted/empty/commands.out"
  echo 'echo "Error: it broke" >&2' > "${work}/planted/empty/demo.sh"
  # a copy of this script judges the folder it lies in; with an argument it does not plant again
  cp "${here}/check.sh" "${work}/planted/check.sh"
  seen="$(sh "${work}/planted/check.sh" planted 2> /dev/null)" && seen="${seen} (exit 0)"
  case "${seen}" in
    'RED empty (nothing to compare)') ;;
    *) echo "RED (the planted empty demo was not seen: ${seen})"; exit 1 ;;
  esac
fi

red=0
# every folder, not every demo.sh: a folder whose demo.sh is gone or misnamed must not pass unseen
for dir in "${here}"/*/; do
  dir="${dir%/}"
  name="${dir##*/}"
  if [ ! -f "${dir}/demo.sh" ]; then
    echo "RED ${name} (no demo.sh)"
    red=1
    continue
  fi
  # a fresh copy, without the expected output
  mkdir -p "${work}/${name}"
  tar -C "${dir}" --exclude=./commands.out -cf - . | tar -xf - -C "${work}/${name}"
  ran=failed
  if sh "${work}/${name}/demo.sh" > "${work}/${name}.new"; then
    ran=ok
  fi
  compared "${dir}/commands.out" "${dir}/leave-out.sed" > "${work}/${name}.want"
  [ -s "${work}/${name}.want" ] || { echo "RED ${name} (nothing to compare)"; red=1; continue; }
  compared "${work}/${name}.new" "${dir}/leave-out.sed" > "${work}/${name}.got"
  if diff -u "${work}/${name}.want" "${work}/${name}.got" && [ "${ran}" = ok ]; then
    echo "ok ${name}"
  else
    echo "RED ${name} (demo.sh ${ran})"
    red=1
  fi
done
exit "${red}"
