#!/bin/sh
# The template as a codespace would build it, on your own machine with the Dev Containers command line
# (needs Docker and Node). No account. The workflow file runs the same make steps on GitHub.
set -eu
cd "$(dirname "$0")" || exit 1
cli=@devcontainers/cli@0.93.0
# the folder the container may write to lies inside a private one, so no other user of this machine can reach it
top="$(mktemp -d)"
id=""
cleanup() {
  if [ -n "${id}" ]; then
    docker rm -f "${id}" >/dev/null
  fi
  rm -rf "${top:?}"
}
trap cleanup EXIT
work="${top}/ws"
mkdir -p "${work}"
tar -cf - . | tar -C "${work}" -xf -
chmod -R a+rwX "${work}"
up="$(npx --yes "${cli}" up --workspace-folder "${work}" 2>"${top}/up.log" | tail -n 1)"
case "${up}" in
  *'"containerId":"'*)
    id="${up##*\"containerId\":\"}"
    id="${id%%\"*}"
    ;;
  *)
    cat "${top}/up.log" >&2
    printf '%s\n' "${up}" >&2
    exit 1
    ;;
esac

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
