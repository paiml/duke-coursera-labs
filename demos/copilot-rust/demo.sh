#!/bin/sh
# The two files of the Copilot lessons, checked by the Rust compiler: no account, no assistant.
set -eu
cd "$(dirname "$0")" || exit 1
rustup toolchain install --profile minimal --no-self-update >/dev/null 2>&1 || true
mkdir -p out
say() { printf '$ %s\n' "$*"; }
say rustc --test first_suggestion.rs --out-dir out
rustc --edition 2024 --test first_suggestion.rs --out-dir out
say out/first_suggestion -q
out/first_suggestion -q
say rustc borrow_error.rs
if rustc --edition 2024 borrow_error.rs --out-dir out 2>&1; then
  echo "borrow_error.rs must not compile" >&2
  exit 1
fi
say "rustc --explain E0502 | head -n 4"
rustc --explain E0502 | head -n 4
say "rustc borrow_fixed.rs --out-dir out && out/borrow_fixed"
rustc --edition 2024 borrow_fixed.rs --out-dir out
out/borrow_fixed
