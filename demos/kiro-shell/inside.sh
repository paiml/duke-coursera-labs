#!/bin/bash
# Inside the container: the lesson's commands, each with what it prints.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
verb=source

# run SHOWN COMMAND... : the line a learner types, what it prints, and a failure
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  case "${status}" in
    0) ;;
    *) printf '[exit %s]\n' "${status}" ;;
  esac
  printf '\n'
}
add_to_path() { export PATH="${HOME}/bin:${PATH}"; }
count() { find . -type f | wc -l; }
busy() { ps -eo pcpu,comm --sort=-pcpu | awk '$1 > 10 && $2 != "ps"'; }
keep() { echo 'count_files() { find . -type f | wc -l; }' >>"${HOME}/.bash_aliases"; }

mkdir -p "${HOME}/kiro-demo"
cd "${HOME}/kiro-demo" || exit 1
cp "${files}/install-kiro.sh" "${files}/tools.sha256" .
run 'sh install-kiro.sh' sh install-kiro.sh
run 'export PATH="$HOME/bin:$PATH"' add_to_path
run 'kiro-cli --version' kiro-cli --version

# the two questions of the lesson, answered by hand; asking Kiro needs a sign-in
mkdir -p project/src project/docs
touch project/README.md project/src/app.py project/src/util.py project/docs/notes.md
cd project || exit 1
run 'find . -type f | wc -l' count
yes >/dev/null &
load=$!
sleep 3
run 'ps -eo pcpu,comm --sort=-pcpu | awk '"'"'$1 > 10 && $2 != "ps"'"'" busy
kill "${load}"
run "echo 'count_files() { find . -type f | wc -l; }' >> ~/.bash_aliases" keep
printf '$ %s ~/.bash_aliases\n\n' "${verb}"
# shellcheck disable=SC1091
. "${HOME}/.bash_aliases"
run 'count_files' count_files
