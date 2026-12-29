#!/bin/sh
# Setup that a film does not show, for a recording in a bare Rust image: Clippy, Cargo Lambda and a first build.
set -eu
rustup component add clippy >/dev/null 2>&1
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y curl >/dev/null 2>&1
mkdir -p tools
curl -sSfL -o tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz \
  https://github.com/cargo-lambda/cargo-lambda/releases/download/v1.9.2/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
here="${PWD}"
(cd tools && sha256sum -c "${here}/tools.sha256") >&2
tar -C /usr/local/bin -xzf tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
cargo test -q --no-run
cargo build -q
