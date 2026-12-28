#!/bin/sh
# The compliance report before and after the reporting logic is improved, on a small tree made here.
# It changes src/: run it in a copy of this folder, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1
rustup toolchain install --profile minimal --no-self-update >/dev/null 2>&1 || true
export CARGO_TERM_COLOR=never CARGO_TARGET_DIR=target CARGO_HOME="${PWD}/.cargo-home"
rm -rf "${PWD:?}/tree"
mkdir -p tree/etc tree/var/log
for file in etc/passwd etc/hosts etc/motd var/log/syslog var/log/app.log; do
  printf 'demo\n' >"tree/${file}"
done
chmod 0644 tree/etc/passwd tree/etc/hosts
chmod 0600 tree/etc/motd
chmod 0640 tree/var/log/syslog
chmod 0666 tree/var/log/app.log
say() { printf '$ %s\n' "$*"; }
cp src/main.rs main.after
cp steps/every-file.rs src/main.rs
say "cargo run -q    # the first version"
cargo run -q --locked
cp main.after src/main.rs
say "cargo run -q    # the improved version"
cargo run -q --locked
