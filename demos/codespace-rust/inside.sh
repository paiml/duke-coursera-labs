#!/bin/sh
# Inside the development container: check the tools, then build, run and test a small program.
set -eu
here="$(pwd)"
export CARGO_TERM_COLOR=never
show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
show rustc --version
show cargo --version
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
cd "${work}" || exit 1
show cargo new hello
cd hello || exit 1
printf '$ cargo run -q\n'
cargo run -q 2>&1
cp "${here}/main.rs" src/main.rs
printf '\n$ cp ~/w/main.rs src/main.rs\n\n'
show cargo run -q
printf '$ cargo test -q 2>&1 | grep result\n'
cargo test -q 2>&1 | grep result | sed 's/; finished in .*//'
