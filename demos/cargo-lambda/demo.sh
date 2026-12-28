#!/bin/sh
# Create, test, call and build a Lambda function in Rust with Cargo Lambda, on your own machine, without AWS.
set -eu
cd "$(dirname "$0")" || exit 1
here="${PWD}"
export CARGO_TERM_COLOR=never CARGO_HOME="${here}/.cargo-home" CARGO_TARGET_DIR="${here}/new/hello/target" RUSTUP_TOOLCHAIN=1.100.1
mkdir -p tools
curl -sSfL -o tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz \
  https://github.com/cargo-lambda/cargo-lambda/releases/download/v1.9.2/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
curl -sSfL -o tools/zig-x86_64-linux-0.15.2.tar.xz https://ziglang.org/download/0.15.2/zig-x86_64-linux-0.15.2.tar.xz
(cd tools && sha256sum -c "${here}/tools.sha256") >&2
tar -C tools -xzf tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
tar -C tools -xJf tools/zig-x86_64-linux-0.15.2.tar.xz
export PATH="${here}/tools:${here}/tools/zig-x86_64-linux-0.15.2:${PATH}"
(cd hello && rustup toolchain install --profile minimal --no-self-update >/dev/null 2>&1) || true

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}

printf '$ cargo lambda --help | grep "^  [a-z]"\n'
cargo lambda --help | grep "^  [a-z]"
printf '\n'
# only the printed lines are needed to do this by hand: the template at one commit, then a project that must equal hello/
rm -rf "${here:?}/new" # what an earlier run left
show mkdir -p new
printf '$ %s %s\n\n' cd new || exit 1
cd new || exit 1
show git clone -q https://github.com/cargo-lambda/new-functions-template.git template
show git -C template checkout -q da7589a382597e53f48dfd4880c8e0d56ea88565
printf '$ cargo lambda new hello --no-interactive --template ./template --render-var lambda_runtime_version=1.0.1\n\n'
cargo lambda new hello --no-interactive --template ./template --render-var lambda_runtime_version=1.0.1 >&2
diff hello/Cargo.toml "${here}/hello/Cargo.toml"
diff -r hello/src "${here}/hello/src"
printf '$ %s %s\n\n' cd hello || exit 1
cd hello || exit 1
show cargo test --quiet
printf '$ cargo lambda watch >../watch.log 2>&1 &\n\n'
cargo lambda watch >../watch.log 2>&1 &
server=$!
trap 'kill "${server}" 2>/dev/null || true; wait "${server}" 2>/dev/null || true' EXIT
n=0
while ! curl -s -o /dev/null http://127.0.0.1:9000/; do
  n=$((n + 1))
  if [ "${n}" -ge 120 ]; then
    echo "the local server did not come up" >&2
    exit 1
  fi
  sleep 1
done
printf '$ cargo lambda invoke --data-ascii '\''{"command": "hi"}'\''\n'
cargo lambda invoke --data-ascii '{"command": "hi"}' 2>&1
printf '\n'
show cargo lambda build --release
show ls target/lambda/hello
