#!/bin/sh
# Runs in the container: every line is printed as it is typed, then run.
set -eu
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show 'rustc --version'
show 'cargo --version'
show 'rust-analyzer --version'
show 'rustup component list --installed'
show 'cargo new hello'
printf '$ %s %s\n\n' cd hello || exit 1
cd hello || exit 1
show 'cat src/main.rs'
show 'sed -i "s/Hello, world!/Hello from Rust in a dev container/" src/main.rs'
show 'cargo run'
show 'cargo clippy'
