#!/bin/sh
# A first Rust program in the image that .devcontainer/devcontainer.json names. Needs Docker; no account.
set -eu
docker run --rm -u vscode -w /tmp mcr.microsoft.com/devcontainers/rust:2-trixie@sha256:b7d424781c0e8b5b2897f0c57cb69a15675cc2bbd260be24dce6e0672914830e sh -c '
  run() { printf "\$ %s\n" "$*"; "$@" 2>&1; printf "\n"; }
  run rustc --version
  run cargo --version
  run rust-analyzer --version
  run rustup component list --installed
  run cargo new hello
  cd hello || exit 1
  run cat src/main.rs
  sed -i "s/Hello, world!/Hello from Rust in a dev container/" src/main.rs
  run cargo run
  run cargo clippy
'
