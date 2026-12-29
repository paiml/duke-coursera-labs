#!/bin/sh
# demos/NAME/steps.toml is what a recorder types for a film. What it types must be what the demo showed and CI
# compared: the lines after "$ " in commands.out, all of them and in the same order. "clear" only wipes the screen.
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# a TOML string in double quotes has its escapes, one in single quotes is as written
typed() {
  sed -n '/^type = "/{s/^type = "\(.*\)"$/\1/;s/\\"/"/g;s/\\\\/\\/g;p;}; s/^type = '\''\(.*\)'\''$/\1/p' "$1" | grep -vx clear
}
# a note after two or more spaces and "#" is shown and not typed
shown() { sed -n 's/^\$ //p' "$1" | sed 's/   *#.*$//'; }

# judge DIR: 0 when steps.toml and commands.out tell the same
judge() {
  grep -qx "demo = \"$(basename "$1")\"" "$1/steps.toml" || return 1
  typed "$1/steps.toml" >"${work}/typed" || return 1
  shown "$1/commands.out" >"${work}/shown"
  [ -s "${work}/typed" ] && diff "${work}/shown" "${work}/typed" >"${work}/diff"
}

# the planted cases: the same words pass; another word, a line not typed and an empty file are red
mkdir -p "${work}/same" "${work}/other" "${work}/short" "${work}/none"
for d in same other short none; do printf '%s\n' '$ ls -l   # a note' 'out' '$ echo "a b"' '$ grep "\." x' >"${work}/${d}/commands.out"; done
cat >"${work}/same/steps.toml" <<'END'
demo = "same"
type = "clear"
type = "ls -l"
type = 'echo "a b"'
type = "grep \"\\.\" x"
END
cat >"${work}/other/steps.toml" <<'END'
demo = "other"
type = "ls -l"
type = 'echo "a c"'
END
cat >"${work}/short/steps.toml" <<'END'
demo = "short"
type = "ls -l"
END
: >"${work}/none/steps.toml"
judge "${work}/same" || { echo 'RED (the planted matching steps were refused)'; exit 1; }
for d in other short none; do
  if judge "${work}/${d}"; then
    echo "RED (the planted wrong steps passed: ${d})"
    exit 1
  fi
done

red=0
for file in "${root}"/demos/*/steps.toml; do
  [ -f "${file}" ] || continue
  dir="${file%/steps.toml}"
  if judge "${dir}"; then
    echo "ok steps ${dir##*/}"
  else
    echo "RED steps ${dir##*/}: what it types is not what commands.out shows"
    cat "${work}/diff" 2>/dev/null || true
    red=1
  fi
done
exit "${red}"
