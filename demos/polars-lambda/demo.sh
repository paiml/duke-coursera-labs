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
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show "cargo test -q 2>&1 | grep result | sed 's/; finished in .*//'"
# the first draft goes in, Clippy names two things, and two edits repair them
cp src/main.rs main.good
trap 'cp "${here}/main.good" "${here}/src/main.rs"' EXIT
show 'cp steps/first-draft.rs src/main.rs'
show "cargo clippy -q -- -D warnings 2>&1 | grep -E '^(error|warning)|-->'"
show "sed -i 's/cities.len() == 0/cities.is_empty()/' src/main.rs"
show "sed -i 's/return cities.join(\", \");/cities.join(\", \")/' src/main.rs"
show "cargo clippy -- -D warnings 2>&1 | grep Finished | sed 's/ in [0-9].*//'"

cargo build -q >&2
printf '$ cargo lambda watch >watch.log 2>&1 &\n\n'
cargo lambda watch >watch.log 2>&1 &
server=$!
trap 'kill "${server}" 2>/dev/null || true; wait "${server}" 2>/dev/null || true; cp "${here}/main.good" "${here}/src/main.rs"' EXIT
# a server that does not come up must fail, not hang: wait here with a limit, then run the line that is shown
n=0
until grep -q 'Runtime server' watch.log; do
  n=$((n + 1))
  if [ "${n}" -ge 120 ]; then
    echo "the local server did not come up" >&2
    exit 1
  fi
  sleep 1
done
show "until grep -q 'Runtime server' watch.log; do sleep 1; done"
show "cargo lambda invoke --data-ascii '{\"filter\": 5}'"
show "cargo lambda invoke --data-ascii '{\"filter\": 100}'"
