#!/bin/sh
# First steps with Kiro CLI that need no sign-in.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.14

docker pull -q "${image}" >/dev/null
tar -cf - . | docker run --rm -i --network host -u vscode "${image}" \
  bash -c "mkdir -p ~/files && tar -C ~/files -xf - && bash ~/files/inside.sh"
