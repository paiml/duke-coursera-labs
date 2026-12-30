#!/bin/sh
# Inside the development container: check the tools, then build, run and test a small program. Every line is
# printed as it is typed, then run.
set -eu
export CARGO_TERM_COLOR=never
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show 'rustc --version'
show 'cargo --version'
cargo test -q >&2
show 'cargo new hello'
printf '$ %s %s\n\n' cd hello || exit 1
cd hello || exit 1
show 'cargo run -q'
show 'cp ../main.rs src/main.rs'
show 'cargo run -q'
show "cargo test -q 2>&1 | grep result | sed 's/; finished in .*//'"
