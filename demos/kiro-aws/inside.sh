#!/bin/bash
# Inside the container: install the pinned release and look at the two commands of a first start.
# Nothing here signs in.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
mkdir -p "${HOME}/kiro-demo"
cd "${HOME}/kiro-demo" || exit 1
cp "${files}/install-kiro.sh" "${files}/tools.sha256" .
printf '$ sh install-kiro.sh\n'
sh install-kiro.sh 2>&1
printf '\n$ export PATH="$HOME/bin:$PATH"\n\n'
export PATH="${HOME}/bin:${PATH}"
printf '$ kiro-cli --version\n'
kiro-cli --version 2>&1
printf '\n$ kiro-cli login --help\n'
kiro-cli login --help 2>&1
printf '\n'
