#!/bin/sh
# The Terraform lesson up to "apply", which needs a Google Cloud account: no account is used here.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.14
docker pull -q "${image}" >/dev/null
# CHECKPOINT_DISABLE: otherwise "terraform version" adds a line as soon as a newer release exists
tar -cf - . | docker run --rm -i -u vscode -e TF_IN_AUTOMATION=1 -e CHECKPOINT_DISABLE=1 "${image}" \
  sh -c "mkdir -p ~/files && tar -C ~/files -xf - && sh ~/files/inside.sh"
