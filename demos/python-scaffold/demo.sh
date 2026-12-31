#!/bin/sh
# The scaffold lesson, run in the image a codespace can use (.devcontainer/devcontainer.json): no account.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.12
docker pull -q "${image}" >/dev/null
# make, pip and pytest are told to print less; the files go in through a pipe
tar -cf - . | docker run --rm -i -u vscode \
  --mount type=tmpfs,destination=/workspaces/scaffold,tmpfs-mode=1777 \
  -w /workspaces/scaffold -e PIP_QUIET=1 -e PIP_DISABLE_PIP_VERSION_CHECK=1 -e MAKEFLAGS=-s -e PYTEST_ADDOPTS="--no-header --tb=short" "${image}" \
  sh -c "mkdir -p ~/files && tar -C ~/files -xf - && sh ~/files/inside.sh"
