#!/bin/sh
# Every demo has its line: in CHANGELOG.md, or in changes/NAME.md until a release moves it there.
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
bt="$(printf '\140')"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# missing ROOT: the demos of ROOT that have no line
missing() {
  for dir in "$1"/demos/*/; do
    name="${dir%/}"
    name="${name##*/}"
    case "${name}" in *[!a-z0-9-]*)
      printf '%s ' "${name}"
      continue
      ;;
    esac
    file="$1/changes/${name}.md"
    said="${bt}demos/${name}${bt}"
    if [ -f "${file}" ] && grep -qF "${said}" "${file}"; then continue; fi
    grep -qF "${said}" "$1/CHANGELOG.md" || printf '%s ' "${name}"
  done
}

# the planted case: a demo with no line, and one whose file is empty, must be named
mkdir -p "${work}/demos/blank" "${work}/demos/filed" "${work}/demos/logged" "${work}/demos/silent" "${work}/changes"
printf -- '- %sdemos/logged%s: a line\n' "${bt}" "${bt}" >"${work}/CHANGELOG.md"
printf -- '- %sdemos/filed%s: a line\n' "${bt}" "${bt}" >"${work}/changes/filed.md"
echo >"${work}/changes/blank.md"
seen="$(missing "${work}")"
if [ "${seen}" != 'blank silent ' ]; then
  echo "RED (the planted demos without a line were not seen: ${seen})"
  exit 1
fi

seen="$(missing "${root}")$(find "${root}/demos" -mindepth 1 -maxdepth 1 -name '.*')"
if [ -n "${seen}" ]; then
  echo "RED: no line in CHANGELOG.md and no changes/NAME.md for: ${seen}"
  exit 1
fi
echo 'ok every demo has its line'
