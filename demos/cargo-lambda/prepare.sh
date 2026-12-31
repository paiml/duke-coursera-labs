#!/bin/sh
# Setup that a film does not show, for a recording in a bare Rust image: Cargo Lambda and Zig, both checked.
set -eu
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y curl git xz-utils >/dev/null 2>&1
here="${PWD}"
mkdir -p tools
curl -sSfL -o tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz \
  https://github.com/cargo-lambda/cargo-lambda/releases/download/v1.9.2/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
curl -sSfL -o tools/zig-x86_64-linux-0.15.2.tar.xz https://ziglang.org/download/0.15.2/zig-x86_64-linux-0.15.2.tar.xz
(cd tools && sha256sum -c "${here}/tools.sha256") >&2
tar -C /usr/local/bin -xzf tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
tar -C /usr/local -xJf tools/zig-x86_64-linux-0.15.2.tar.xz
ln -sf /usr/local/zig-x86_64-linux-0.15.2/zig /usr/local/bin/zig
