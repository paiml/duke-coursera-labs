#!/bin/sh
# A first Rust program in the image that .devcontainer/devcontainer.json names. Needs Docker; no account, no network.
set -eu
cd "$(dirname "$0")" || exit 1
docker run --rm -i --network none -u vscode -w /tmp mcr.microsoft.com/devcontainers/rust:2-trixie@sha256:b7d424781c0e8b5b2897f0c57cb69a15675cc2bbd260be24dce6e0672914830e sh -s <inside.sh
