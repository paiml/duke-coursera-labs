#!/usr/bin/env bash
# Run each step of steps.toml, check its exit code, and compare what it prints with commands.out.
# Usage: steps.sh [--print]
#   --print: write the transcript to the screen and do not compare it.
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

mode="${1:-}"
case "${mode}" in
  '' | --print) ;;
  *) echo "usage: steps.sh [--print]" >&2; exit 2 ;;
esac

# Some versions of wc count one word less in the plain C locale, so the locale is part of the steps.
LC_ALL="$(sed -n 's/^env = { LC_ALL = "\(.*\)" }$/\1/p' steps.toml)"
export LC_ALL

work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

field() {
  sed -n "s/^$1 = //p" <<<"$2"
}

# One step is a paragraph of steps.toml that starts with [[step]].
run_step() {
  local block="$1" id cmd want limit got=0
  id="$(field id "${block}")"
  cmd="$(field type "${block}")"
  want="$(field exit "${block}")"
  limit="$(field timeout_s "${block}")"
  cmd="${cmd#\'\'\'}"
  cmd="${cmd%\'\'\'}"
  if [ -z "${id}" ] || [ -z "${cmd}" ] || [ -z "${want}" ] || [ -z "${limit}" ]; then
    echo "steps.toml: a step has no id, type, exit or timeout_s: ${block}" >&2
    return 1
  fi
  printf '$ %s\n' "${cmd}"
  printf '%s\n' "${cmd}" >"${work}/step"
  timeout "${limit}" bash "${work}/step" </dev/null || got="$?"
  if [ "${got}" -ne "${want}" ]; then
    echo "step ${id}: exit code ${got}, expected ${want}" >&2
    return 1
  fi
}

run_all() {
  local block='' line count=0
  while IFS= read -r line || [ -n "${line}" ]; do
    if [ "${line}" = '[[step]]' ]; then
      if [ "${count}" -gt 0 ]; then
        run_step "${block}" || return 1
      fi
      count="$((count + 1))"
      block=''
    elif [ "${count}" -gt 0 ]; then
      block="${block}${line}"$'\n'
    fi
  done <steps.toml
  if [ "${count}" -eq 0 ]; then
    echo "steps.toml has no step" >&2
    return 1
  fi
  run_step "${block}"
}

if [ "${mode}" = '--print' ]; then
  run_all
  exit 0
fi

actual="$(run_all)"
# wc of BSD and macOS puts spaces before a number. They are not part of the answer.
if diff <(sed 's/^ *//' commands.out) <(sed 's/^ *//' <<<"${actual}"); then
  echo "ok: every step has its exit code and prints what commands.out says"
else
  echo "the steps print something else than commands.out" >&2
  exit 1
fi
