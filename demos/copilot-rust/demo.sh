#!/bin/sh
# The files of the Copilot lessons, checked by the Rust compiler: no account, no assistant.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
# a copy to work in, because one of the typed lines edits a file
cp -R "${here}/first_suggestion.rs" "${here}/borrow_error.rs" "${here}/borrow_fixed.rs" \
  "${here}/rust-toolchain.toml" "${here}/Cargo.toml" "${here}/tests" "${work}/"
cd "${work}" || exit 1
rustup toolchain install --profile minimal --no-self-update >/dev/null 2>&1 || true
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
}
show 'rustc --test first_suggestion.rs --out-dir out'
show 'out/first_suggestion -q'
printf '$ rustc borrow_error.rs\n'
if rustc borrow_error.rs 2>&1; then
  echo "borrow_error.rs must not compile" >&2
  exit 1
fi
show 'rustc --explain E0502 | head -n 4'
show 'sed -i "s/&scores\[0\]/scores[0]/" borrow_error.rs'
# the typed line must give exactly the fixed file
cmp borrow_error.rs "${here}/borrow_fixed.rs"
show 'rustc borrow_error.rs && ./borrow_error'
CARGO_TARGET_DIR="${work}/target" cargo test -q >&2
