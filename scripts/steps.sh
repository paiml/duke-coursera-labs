#!/bin/sh
# demos/NAME/steps.toml is what a recorder types for a film. All it types or sends must be what the demo showed and CI
# compared, all of it and in the same order. In commands.out:
#   $ CMD            a typed command; a note after two spaces and "# " without quotes is not typed
#   > keys: A B      keys sent to a running program
#   > text: T        text sent to a running program
#   > edit: F -> T   a file replaced between two commands
# scripts/steps.awk reads steps.toml in one closed form; a line in any other form is red. "clear" only wipes the
# screen. prepare.sh is setup that a film does not show, and this check does not compare it.
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# judge DIR: 0 when steps.toml and commands.out tell the same
judge() {
  name="${1##*/}"
  grep -qx "demo = \"${name}\"" "$1/steps.toml" || return 1
  awk -f "${root}/scripts/steps.awk" "$1/steps.toml" >"${work}/typed" || return 1
  sed -n -e '/^\$ /{s///;s/   *# [^"'\'']*$//;p;}' -e '/^> keys: /p' -e '/^> text: /p' -e '/^> edit: /p' \
    "$1/commands.out" >"${work}/shown"
  [ -s "${work}/typed" ] && diff "${work}/shown" "${work}/typed"
}
# refused WHAT: the planted folder must be red
refused() {
  if judge "${work}/p" >"${work}/out" 2>&1; then
    echo "RED (planted steps passed: $1)"
    exit 1
  fi
}

# the planted cases: one file that tells the same, then each way to type, send or hide something
mkdir -p "${work}/p"
cat >"${work}/p/commands.out" <<'END'
$ ls -l   # a note
out
$ echo "a  # b"
$ grep '\.' "x"
> keys: n enter
> text: yes
> edit: a.rs -> b.rs
END
cat >"${work}/same" <<'END'
demo = "p"
[[step]]
kind = "run"
type = "ls -l"
[[step]]
kind = "run"
type = 'echo "a  # b"'
[[step]]
kind = "run"
type = "grep '\\.' \"x\""
[[step]]
kind = "ready"
text = "listening"
[[step]]
kind = "keys"
keys = ["n", "enter"]
[[step]]
kind = "keys"
text = "yes"
[[step]]
kind = "edit"
from = "a.rs"
to = "b.rs"
END
cp "${work}/same" "${work}/p/steps.toml"
if ! judge "${work}/p"; then
  echo 'RED (the planted matching steps were refused)'
  exit 1
fi
cat >"${work}/more" <<'END'
[[step]]
kind = "run"
END
while IFS= read -r line; do
  cat "${work}/same" "${work}/more" >"${work}/p/steps.toml"
  printf '%s\n' "${line}" >>"${work}/p/steps.toml"
  refused "${line}"
done <<'END'
type = "rm x"
type="rm x"
 type = "rm x"
"type" = "rm x"
type = 'rm x' # note
why = '''
type = "ls\n"
keys = ["rm x"]
text = "rm x"
prepare = "rm x"
step = { type = "rm x" }
END
grep -v '^to = ' "${work}/same" >"${work}/p/steps.toml"
refused 'a part is missing'
# a step that shows its line twice and types it twice, which no recorder reads; then a line under a header that is no step
printf 'demo = "p"\n' >"${work}/one"
cat "${work}/one" "${work}/more" >"${work}/p/steps.toml"
printf 'type = "ls -l"\ntype = "ls -l"\n' >>"${work}/p/steps.toml"
printf '%s\n' '$ ls -l' '$ ls -l' >"${work}/p/commands.out"
refused 'two type lines in one step'
cat >"${work}/pane" <<'END'
[[pane]]
END
cat >"${work}/environment" <<'END'
[environment]
END
printf '%s\n' '$ ls -l' >"${work}/p/commands.out"
for head in pane environment; do
  cat "${work}/one" "${work}/more" "${work}/${head}" >"${work}/p/steps.toml"
  printf 'type = "ls -l"\n' >>"${work}/p/steps.toml"
  refused "a type line under ${head}"
done

red=0
for file in "${root}"/demos/*/steps.toml; do
  [ -e "${file}" ] || [ -h "${file}" ] || continue
  dir="${file%/steps.toml}"
  if judge "${dir}"; then
    echo "ok steps ${dir##*/}"
  else
    echo "RED steps ${dir##*/}: what it types is not what commands.out shows"
    red=1
  fi
done
exit "${red}"
