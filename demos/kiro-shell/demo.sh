#!/bin/sh
# The Kiro lesson's parts that need no sign-in: install the tool, then run and keep the two commands.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.14
docker pull -q "${image}" >/dev/null
tar -cf - . | docker run --rm -i -u vscode "${image}" \
  bash -c "mkdir -p ~/files && tar -C ~/files -xf - && bash ~/files/inside.sh"
