#!/bin/sh
# What the film of this lesson shows: the outline, and the tests of a code sample for one of its topics.
set -eu
cd "$(dirname "$0")" || exit 1
rustup toolchain install --profile minimal --no-self-update >/dev/null 2>&1 || true
export CARGO_TERM_COLOR=never CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=1 CARGO_TARGET_DIR=target CARGO_HOME="${PWD}/.cargo-home"
printf '$ cat outline.md\n'
cat outline.md
printf '$ cargo test --quiet\n'
cargo test --quiet 2>&1
