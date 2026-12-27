#!/bin/sh
# The commands that the film of this lesson shows, in order. Each cp is the edit between two of them.
# It changes src/: run it in a copy of this folder, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1
rustup toolchain install --profile minimal --no-self-update >/dev/null 2>&1 || true
export CARGO_TERM_COLOR=never CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=1 CARGO_TARGET_DIR=target CARGO_HOME="${PWD}/.cargo-home"

show() {
  printf '$ %s\n' "$*"
  code=0
  "$@" 2>&1 || code=$?
  printf '[exit %s]\n' "${code}"
}

show cargo run
cp steps/words.rs src/main.rs
# words.txt stands for what a person would type
printf '$ cargo run < words.txt\n'
code=0
cargo run < words.txt 2>&1 || code=$?
printf '[exit %s]\n' "${code}"
