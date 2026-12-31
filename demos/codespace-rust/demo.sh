#!/bin/sh
# The same container image a codespace would start from devcontainer.json, here with Docker.
set -eu
cd "$(dirname "$0")" || exit 1
img=mcr.microsoft.com/devcontainers/rust:2.1.7-trixie
grep -q "\"${img}\"" .devcontainer/devcontainer.json || exit 1   # the same image as the codespace
docker pull -q "${img}" >/dev/null
tar -cf - . | docker run --rm -i --network none -u vscode "${img}" \
  bash -c 'mkdir -p ~/w && tar -C ~/w -xf - && cd ~/w && sh inside.sh'
