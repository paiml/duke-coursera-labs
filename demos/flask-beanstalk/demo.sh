#!/bin/sh
# The Beanstalk lesson up to the first step that needs an AWS account, in the image a codespace can use.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.14
docker pull -q "${image}" >/dev/null
tar -cf - . | docker run --rm -i -u vscode -e PIP_QUIET=1 -e PIP_DISABLE_PIP_VERSION_CHECK=1 "${image}" \
  sh -c "mkdir -p ~/files && tar -C ~/files -xf - && sh ~/files/inside.sh"
