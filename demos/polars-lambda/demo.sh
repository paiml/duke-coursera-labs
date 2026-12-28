#!/bin/sh
# Test, check with Clippy, and call a Rust Lambda function that uses Polars, on your own machine.
set -eu
cd "$(dirname "$0")" || exit 1
here="${PWD}"
export CARGO_TERM_COLOR=never CARGO_HOME="${here}/.cargo-home" CARGO_TARGET_DIR="${here}/target"
mkdir -p tools
curl -sSfL -o tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz \
  https://github.com/cargo-lambda/cargo-lambda/releases/download/v1.9.2/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
(cd tools && sha256sum -c "${here}/tools.sha256") >&2
tar -C tools -xzf tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
export PATH="${here}/tools:${PATH}"
rustup toolchain install --profile minimal --component clippy --no-self-update >/dev/null 2>&1 || true

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
lint() {
  cargo clippy -q -- -D warnings 2>&1 | grep -E '^(error|warning)|-->' || true
}

printf '$ cargo test -q 2>&1 | grep result\n'
cargo test -q 2>&1 | grep result | sed 's/; finished in .*//'
printf '\n'

cp src/main.rs main.good
cp steps/first-draft.rs src/main.rs
printf '$ cargo clippy -- -D warnings          # on the first draft\n'
lint
printf '\n'
cp main.good src/main.rs
printf '$ cargo clippy -- -D warnings          # after the two changes\n'
cargo clippy -- -D warnings >lint.log 2>&1 || { cat lint.log; exit 1; }
sed -n 's/ in [0-9].*//; /Finished/p' lint.log   # the last line of Clippy, without the time
rm -f lint.log
printf '\n'

cargo build -q >&2
printf '$ cargo lambda watch >watch.log 2>&1 &\n\n'
cargo lambda watch >watch.log 2>&1 &
server=$!
trap 'kill "${server}" 2>/dev/null || true; wait "${server}" 2>/dev/null || true' EXIT
n=0
while ! curl -s -o /dev/null http://127.0.0.1:9000/; do
  n=$((n + 1))
  if [ "${n}" -ge 120 ]; then
    cat watch.log >&2
    exit 1
  fi
  sleep 1
done
printf '$ cargo lambda invoke --data-ascii '\''{"filter": 5}'\''\n'
cargo lambda invoke --data-ascii '{"filter": 5}' 2>/dev/null
printf '\n\n$ cargo lambda invoke --data-ascii '\''{"filter": 100}'\''\n'
cargo lambda invoke --data-ascii '{"filter": 100}' 2>/dev/null
printf '\n'
