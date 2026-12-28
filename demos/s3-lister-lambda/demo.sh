#!/bin/sh
# A Rust Lambda function that lists S3 buckets, made from an empty folder in three parts. S3 is played
# by moto on this machine, so no AWS account is needed and nothing is deployed.
set -eu
cd "$(dirname "$0")" || exit 1
here="${PWD}"
export CARGO_TERM_COLOR=never CARGO_HOME="${here}/.cargo-home" CARGO_TARGET_DIR="${here}/target"
export RUSTUP_TOOLCHAIN=1.100.1
moto=motoserver/moto:5.2.7
cli=amazon/aws-cli:2.38.5
mkdir -p tools
curl -sSfL -o tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz \
  https://github.com/cargo-lambda/cargo-lambda/releases/download/v1.9.2/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
curl -sSfL -o tools/zig-x86_64-linux-0.15.2.tar.xz https://ziglang.org/download/0.15.2/zig-x86_64-linux-0.15.2.tar.xz
(cd tools && sha256sum -c "${here}/tools.sha256") >&2
tar -C tools -xzf tools/cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
tar -C tools -xJf tools/zig-x86_64-linux-0.15.2.tar.xz
export PATH="${here}/tools:${here}/tools/zig-x86_64-linux-0.15.2:${PATH}"
rustup toolchain install 1.100.1 --profile minimal --component clippy --component rustfmt \
  --target aarch64-unknown-linux-gnu --no-self-update >/dev/null 2>&1 || true
server=''
log="${here}/watch.log"
stop() {
  if [ -n "${server}" ]; then
    kill "${server}" 2>/dev/null || true
    wait "${server}" 2>/dev/null || true
    server=''
  fi
}
trap 'stop; docker rm -f moto-lambda >/dev/null 2>&1 || true' EXIT

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
watch() {
  printf '$ make watch            # runs cargo lambda watch, in a second terminal\n\n'
  cargo lambda watch >"${log}" 2>&1 &
  server=$!
  n=0
  while ! curl -s -o /dev/null http://127.0.0.1:9000/; do
    n=$((n + 1))
    if [ "${n}" -ge 180 ]; then
      cat "${log}" >&2
      exit 1
    fi
    sleep 1
  done
}
invoke() {
  printf '$ cargo lambda invoke --data-ascii '\''%s'\''\n' "$1"
  cargo lambda invoke --data-ascii "$1" 2>/dev/null
  printf '\n\n'
}

echo '== part one'
rm -rf "${here:?}/new"
mkdir -p new
cd new || exit 1
git clone -q https://github.com/cargo-lambda/new-functions-template.git ../template 2>/dev/null || true
git -C ../template checkout -q da7589a382597e53f48dfd4880c8e0d56ea88565
printf '$ cargo lambda new s3-bucket-lister\n\n'
cargo lambda new s3-bucket-lister --no-interactive --template ../template \
  --render-var lambda_runtime_version=1.5.1 >&2
cd s3-bucket-lister || exit 1
cp "${here}/Makefile" .
show ls . src
show cat Makefile
watch
invoke '{"command": "hi"}'
stop

echo '== part two'
show cargo add -q aws-config@1.15.0 aws-sdk-s3@1.167.0
show cat Cargo.toml
cp "${here}/steps/not-async.rs" src/main.rs
printf '$ cargo build 2>&1 | grep -A7 "^error"\n'
cargo build -q 2>&1 | grep -A7 '^error' | head -n 8
printf '\n'
cp "${here}/final/main.rs" src/main.rs
rm -f src/generic_handler.rs   # our handler is in main.rs now
printf '$ make lint\n'
make -s lint >lint.log 2>&1 || { cat lint.log; exit 1; }
sed -n 's/ in [0-9].*//; /Finished/p' lint.log   # the last line of Clippy, without the time
rm -f lint.log
printf '\n'

docker pull -q "${moto}" >/dev/null
docker pull -q "${cli}" >/dev/null
docker run -d --name moto-lambda -p 127.0.0.1:15055:5000 "${moto}" >/dev/null
export AWS_ENDPOINT_URL=http://127.0.0.1:15055 AWS_REGION=us-east-1 AWS_ACCESS_KEY_ID=local AWS_SECRET_ACCESS_KEY=local
s3() {
  docker run --rm --network host -e AWS_ENDPOINT_URL -e AWS_REGION -e AWS_ACCESS_KEY_ID \
    -e AWS_SECRET_ACCESS_KEY "${cli}" s3 "$@"
}
n=0
while ! s3 ls >/dev/null 2>&1; do
  n=$((n + 1))
  if [ "${n}" -ge 30 ]; then
    echo 'the local stand-in did not answer' >&2
    exit 1
  fi
  sleep 1
done
show_s3() {
  printf '$ aws s3 %s\n' "$*"
  s3 "$@" 2>&1
  printf '\n'
}
show_s3 mb s3://course-data
show_s3 mb s3://course-logs
cargo build -q >&2
watch
invoke '{"command": "list"}'
printf '# the watch terminal says:\n'
grep -o 'found [0-9]* buckets' "${log}"
printf '\n'
printf '$ cargo lambda invoke --data-ascii %s\n' "'{\"command\": \"delete\"}'"
cargo lambda invoke --data-ascii '{"command": "delete"}' 2>&1 || true
printf '\n'
stop

echo '== part three'
printf '$ cargo lambda build --release --arm64\n\n'
cargo lambda build --release --arm64 -q >build.log 2>&1 || { cat build.log; exit 1; }
rm -f build.log
printf '$ file target/lambda/s3-bucket-lister/bootstrap | cut -d, -f1,2\n'
file "${CARGO_TARGET_DIR}/lambda/s3-bucket-lister/bootstrap" | cut -d: -f2 | cut -d, -f1,2
printf '\n'
cp "${here}/policy.json" .
show cat policy.json
git init -q
printf '$ git init -q && git add . && git status --short\n'
git add .
git status --short
