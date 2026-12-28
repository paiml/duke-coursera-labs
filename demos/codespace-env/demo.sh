#!/bin/sh
# The environment a codespace would build from .devcontainer/, built on your own machine with the
# Dev Containers command line (needs Docker and Node). No account.
set -eu
cd "$(dirname "$0")" || exit 1
cli=@devcontainers/cli@0.93.0
work="$(mktemp -d)"
tar -cf - . | tar -C "${work}" -xf -
chmod -R a+rwX "${work}"
up="$(npx --yes "${cli}" up --workspace-folder "${work}" 2>/dev/null | tail -n 1)"
id="$(printf '%s' "${up}" | sed 's/.*"containerId":"\([0-9a-f]*\)".*/\1/')"
trap 'docker rm -f "${id}" >/dev/null' EXIT

# run SHOWN COMMAND... : the line typed in the codespace terminal, and what it prints
run() {
  printf '$ %s\n' "$1"
  shift
  npx --yes "${cli}" exec --workspace-folder "${work}" "$@" 2>/dev/null
  printf '\n'
}

run 'cat .devcontainer/devcontainer.json' cat .devcontainer/devcontainer.json
run 'whoami' whoami
run 'head -n 1 /etc/os-release' head -n 1 /etc/os-release
run 'python --version' python --version
run 'pytest --version' pytest --version
run 'pytest -q' pytest -q -p no:cacheprovider
