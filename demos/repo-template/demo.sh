#!/bin/sh
# The template as a codespace would build it, on your own machine with the Dev Containers command line
# (needs Docker and Node). No account. The workflow file runs the same make steps on GitHub.
set -eu
cd "$(dirname "$0")" || exit 1
cli=@devcontainers/cli@0.93.0
work="$(mktemp -d)"
tar -cf - . | tar -C "${work}" -xf -
chmod -R a+rwX "${work}"
up="$(npx --yes "${cli}" up --workspace-folder "${work}" 2>/dev/null | tail -n 1)"
id="$(printf '%s' "${up}" | sed 's/.*"containerId":"\([0-9a-f]*\)".*/\1/')"
trap 'docker rm -f "${id}" >/dev/null' EXIT

# run COMMAND... : the line typed in the codespace terminal, and what it prints
run() {
  printf '$ %s\n' "$*"
  npx --yes "${cli}" exec --workspace-folder "${work}" "$@" 2>/dev/null
  printf '\n'
}

run ls -A
run cat .devcontainer/devcontainer.json
run cat Makefile
run python --version
run make lint
run make test
run cat .github/workflows/ci.yml
