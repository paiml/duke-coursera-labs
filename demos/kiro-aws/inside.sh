#!/bin/bash
# Inside the container: install the pinned release and look at the two commands of a first start.
# Nothing here signs in.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
mkdir -p "${HOME}/kiro-demo"
cd "${HOME}/kiro-demo" || exit 1
cp "${files}/install-kiro.sh" "${files}/tools.sha256" .
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show 'cat install-kiro.sh'
show 'sh install-kiro.sh'
printf '$ export PATH="$HOME/bin:$PATH"\n\n'
export PATH="${HOME}/bin:${PATH}"
show 'kiro-cli --version'
# the help is longer than one screen: two pages
show "kiro-cli login --help | sed -n '1,22p'"
show "kiro-cli login --help | sed -n '23,\$p'"
