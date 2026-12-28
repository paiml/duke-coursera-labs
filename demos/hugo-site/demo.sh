#!/bin/sh
# The three Hugo lessons on your own machine, in the dev container image: no account and no cloud.
# It needs the network, for the Hugo release and the theme.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.12

docker pull -q "${image}" >/dev/null
# the files go in through a pipe, so the user in the container needs no rights on this folder
tar -cf - . | docker run --rm -i -u vscode \
  --mount type=tmpfs,destination=/workspaces/hugo-site,tmpfs-mode=1777 \
  -w /workspaces/hugo-site "${image}" \
  sh -c "mkdir -p ~/files && tar -C ~/files -xf - && sh ~/files/inside.sh"
