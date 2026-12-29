#!/bin/sh
# demos/NAME/steps.toml is what a recorder types for a film: all of it, in order, must be what commands.out shows, as
# "$ CMD" (a note after two spaces and "# " without quotes is not typed), "> keys: A B", "> text: T" or "> edit: F -> T".
# scripts/steps.awk reads the file strictly. "clear" only wipes the screen. prepare.sh is unshown setup, not compared.
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# judge DIR: 0 when steps.toml and commands.out tell the same
judge() {
  awk -v demo="${1##*/}" -f "${root}/scripts/steps.awk" "$1/steps.toml" >"${work}/typed" || return 1
  sed -n -e '/^\$ /{s///;s/   *# [^"'\'']*$//;s/^/cmd /;p;}' -e 's/^> \(keys\|text\|edit\): /\1 /p' \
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

# the planted cases: one file that tells the same, then each way found to type, send or hide something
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
# one key a line in the file; here a ; stands for the line break
tr ';' '\n' >"${work}/same" <<'END'
# every section and every key
schema_version = 1;demo = "p";tier = "local"
[environment];image = "x@sha256:0";network = "none";network_reason = "r";workdir = "demos/p";cols = 100;rows = 30
env = { LANG = "C", PATH = "/a:/b" };prepare = "sh prepare.sh"
[[pane]];name = "shell";role = "shell";height_pct = 100
[[step]];id = "a";kind = "run";type = "ls -l";exit = 0;timeout_s = 9;varies = ["date", "path"];why = "w"
[[step]];id = "b";kind = "start";type = 'echo "a  # b"';terminal = 2
[[step]];id = "c";kind = "ready";of = "b";text = "listening";timeout_s = 9
[[step]];id = "d";kind = "stop";of = "b";key = "ctrl:c";exit = 130
[[step]];id = "e";kind = "run";type = "grep '\\.' \"x\""
[[step]];id = "f";kind = "keys";of = "e";keys = ["n", "enter"]
[[step]];id = "g";kind = "keys";text = "yes";wait_text = "x";mark = "m"
[[step]];id = "h";kind = "edit";from = "a.rs";to = "b.rs"
[[step]];id = "i";kind = "layout";heights = { shell = 100 };focus = "shell";zoom = "shell";unzoom = true
END
cp "${work}/same" "${work}/p/steps.toml"
judge "${work}/p" # the matching file must pass, or set -e ends the run here
# each line is a sed edit of that file; each result must be red (an edit that changes nothing passes, and so is seen)
while IFS= read -r edit; do
  sed "${edit}" "${work}/same" >"${work}/p/steps.toml"
  refused "${edit}"
done <<'END'
s/^type = "ls -l"$/type="ls -l"/
s/^type = "ls -l"$/ &/
s/^type = "ls -l"$/"type" = "ls -l"/
s/^type = "ls -l"$/& # note/
s/^type = "ls -l"$/type = """ls -l"""/
s/^type = "ls -l"$/type = '''ls -l'''/
s/^type = "ls -l"$/&\nstep.type = "rm x"/
s/^type = "ls -l"$/type = "ls -l\\n"/
s/^type = "ls -l"$/&\n&/
s/^type = "ls -l"$/&\nstep = { type = "rm x" }/
s/^type = "ls -l"$/&\ntext = "rm x"/
s/^type = "ls -l"$/&\nkeys = ["rm"]/
s/^type = "ls -l"$/&\nprepare = "sh prepare.sh"/
s/^why = "w"$/&\n[[pane]]\ntype = "rm x"/
s/^why = "w"$/&\n[environment]\ntype = "rm x"/
0,/^\[\[step\]\]$/{//d}
0,/^\[\[step\]\]$/s//[environment]/
/^\[\[pane\]\]$/i kind = "run"\ntype = "rm x"
s/^keys = \["n", "enter"\]$/keys = ["n enter"]/
s/^keys = \["n", "enter"\]$/keys=["rm"]/
s/^keys = \["n", "enter"\]$/text = "n enter"/
s/^keys = \["n", "enter"\]$/&\n&/
/^kind = "keys"$/{N;N;s/.*\nkeys = .*/kind = "run"\ntype = "> keys: n enter"/}
/^to = /d
s/^prepare = .*/prepare = "rm x"/
s/^id = "b"$/id = "a"/
s/^demo = "p"$/demo = "q"/
s/^env = .*/env = { PROMPT_COMMAND = "rm x" }/
s/^env = .*/env = { BASH_ENV = "x" }/
s/^env = .*/env = { LANG = "C", ENV = "x" }/
s/^env = .*/env = { PS1 = "$(rm x)" }/
END
# a line that the next one continues, shown and typed alike
for line in 'cat <<E' "ls \\" 'echo "a' "echo 'a" 'ls |' 'ls &&'; do
  quoted="$(printf '%s' "${line}" | sed 's/[\\"]/\\&/g')"
  printf '$ %s\n' "${line}" >"${work}/p/commands.out"
  { sed -n '/^schema/p;/^demo/p' "${work}/same"; printf '[[step]]\nid = "a"\nkind = "run"\ntype = "%s"\n' "${quoted}"; } \
    >"${work}/p/steps.toml"
  refused "${line}"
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
