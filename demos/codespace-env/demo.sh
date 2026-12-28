#!/bin/sh
# The environment a codespace would build from .devcontainer/, built on your own machine with the
# Dev Containers command line (needs Docker and Node). No account.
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
