#!/bin/sh
# Run each demo's commands again and compare what they print with its commands.out, which is what the lesson film shows.
# A demo is a folder demos/NAME/ with a demo.sh. One that cannot run here is red, never skipped.
# What differs on every run (a new id, a time) is left out by the demo's own leave-out.sed, which says what and why.
# A demo whose output comes from a model has margins.tsv and margins.sh: it runs 4 times, every run must give the same,
# and margins.sh must find each answer far enough from the next choice.
# SHARD=i/n runs every n-th folder, counted from the i-th: CI splits the demos over n jobs this way.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
shard="${SHARD:-1/1}"
part="${shard%/*}"
total="${shard#*/}"
case "${shard}" in
  *[!0-9/]* | */*/* | /* | */) formed=no ;;
  */*) formed=yes ;;
  *) formed=no ;;
esac
if [ "${formed}" = no ]; then
  echo "RED (SHARD must be i/n, not ${shard})"
  exit 1
fi
if [ "${part}" -lt 1 ] || [ "${part}" -gt "${total}" ]; then
  echo "RED (SHARD must be i/n with i from 1 to n, not ${shard})"
  exit 1
fi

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
  seen="$(SHARD=1/1 sh "${work}/planted/check.sh" planted 2> /dev/null)" && seen="${seen} (exit 0)"
  case "${seen}" in
    'RED empty (nothing to compare)') ;;
    *) echo "RED (the planted empty demo was not seen: ${seen})"; exit 1 ;;
  esac
  # the planted split: three folders over two parts, each judged once and none left out
  mkdir -p "${work}/split/a" "${work}/split/b" "${work}/split/c"
  cp "${here}/check.sh" "${work}/split/check.sh"
  seen="$(SHARD=1/2 sh "${work}/split/check.sh" planted || true; SHARD=2/2 sh "${work}/split/check.sh" planted || true)"
  want="$(printf 'RED a (no demo.sh)\nRED c (no demo.sh)\nRED b (no demo.sh)')"
  [ "${seen}" = "${want}" ] || { echo "RED (the planted split missed a folder: ${seen})"; exit 1; }
fi

# asks_model DIR : some file of the demo calls a model. Planted: the call stands in a helper, not in demo.sh.
asks_model() { grep -r -q '/completion' "$1"; }
mkdir -p "${work}/.planted" && echo 'sh helper.sh' >"${work}/.planted/demo.sh" && echo '/v1/chat/completions' >"${work}/.planted/helper.sh"
red=0
asks_model "${work}/.planted" || { echo 'RED (the planted call in a helper file was not seen)'; red=1; }

# every folder, not every demo.sh: a folder whose demo.sh is gone or misnamed must not pass unseen
index=0
for dir in "${here}"/*/; do
  index=$((index + 1))
  turn=$(( (index - 1) % total + 1 ))
  [ "${turn}" -eq "${part}" ] || continue
  dir="${dir%/}"
  name="${dir##*/}"
  if [ ! -f "${dir}/demo.sh" ]; then
    echo "RED ${name} (no demo.sh)"
    red=1
    continue
  fi
  count=1
  if [ -f "${dir}/margins.tsv" ]; then
    count=4
  elif asks_model "${dir}"; then
    echo "RED ${name} (a model answers, but there is no margins.tsv)"
    red=1
    continue
  fi
  compared "${dir}/commands.out" "${dir}/leave-out.sed" > "${work}/${name}.want"
  [ -s "${work}/${name}.want" ] || { echo "RED ${name} (nothing to compare)"; red=1; continue; }
  good=yes
  i=0
  while [ "${i}" -lt "${count}" ] && [ "${good}" = yes ]; do
    i=$((i + 1))
    # a fresh copy, without the expected output
    rm -rf "${work:?}/${name}"
    mkdir -p "${work}/${name}"
    tar -C "${dir}" --exclude=./commands.out -cf - . | tar -xf - -C "${work}/${name}"
    ran=failed
    if sh "${work}/${name}/demo.sh" > "${work}/${name}.new"; then
      ran=ok
    fi
    compared "${work}/${name}.new" "${dir}/leave-out.sed" > "${work}/${name}.got"
    if ! diff -u "${work}/${name}.want" "${work}/${name}.got" || [ "${ran}" != ok ]; then
      good="run ${i} of ${count}: demo.sh ${ran}"
    fi
  done
  if [ "${good}" = yes ] && [ "${count}" -gt 1 ] && ! sh "${work}/${name}/margins.sh"; then
    good="margins.sh"
  fi
  if [ "${good}" = yes ]; then
    echo "ok ${name} (runs: ${count})"
  else
    echo "RED ${name} (${good})"
    red=1
  fi
done
exit "${red}"
