#!/bin/sh
# A Rust Lambda function made with Cargo Lambda, called, changed and called again. No AWS account.
set -eu
cd "$(dirname "$0")" || exit 1
here="${PWD}"
unset MAKEFLAGS MAKELEVEL MFLAGS # make is typed in a terminal here, also when a make started this file
export CARGO_TERM_COLOR=never CARGO_HOME="${here}/.cargo-home" CARGO_TARGET_DIR=target
export RUSTUP_TOOLCHAIN=1.100.1
tool=cargo-lambda-v1.9.2.x86_64-unknown-linux-musl.tar.gz
mkdir -p tools
curl -sSfL -o "tools/${tool}" "https://github.com/cargo-lambda/cargo-lambda/releases/download/v1.9.2/${tool}"
zig=zig-x86_64-linux-0.15.2.tar.xz # the linker for arm64
curl -sSfL -o "tools/${zig}" "https://ziglang.org/download/0.15.2/${zig}"
(cd tools && sha256sum -c "${here}/tools.sha256") >&2
tar -C tools -xzf "tools/${tool}"
tar -C tools -xJf "tools/${zig}"
export PATH="${here}/tools:${here}/tools/zig-x86_64-linux-0.15.2:${PATH}"
rustup toolchain install 1.100.1 --profile minimal --component clippy --component rustfmt --target aarch64-unknown-linux-gnu --no-self-update >/dev/null 2>&1 || true
cargo test --manifest-path "${here}/Cargo.toml" -q >&2
server=''
trap '[ -z "${server}" ] || kill "${server}" 2>/dev/null || true' EXIT
# until_true WHAT COMMAND: wait up to 3 minutes for COMMAND to succeed
until_true() {
  what="$1"
  shift
  n=0
  until "$@" >/dev/null 2>&1; do
    n=$((n + 1))
    if [ "${n}" -ge 180 ]; then
      echo "waited too long for ${what}" >&2
      exit 1
    fi
    sleep 1
  done
}
show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
hi='{"command": "hi"}'
invoke() {
  printf "\$ cargo lambda invoke --data-ascii '%s'\n" "${hi}"
  cargo lambda invoke --data-ascii "${hi}" 2>/dev/null | tee -a "${here}/new/answers"
  printf '\n\n'
}
answers_with() { cargo lambda invoke --data-ascii "${hi}" 2>/dev/null | grep -q "$1"; }
# the official project template at a fixed commit, beside the folder the lesson works in
rm -rf "${here:?}/new" "${here:?}/template" # what an earlier run left
git clone -q https://github.com/cargo-lambda/new-functions-template.git template
git -C template checkout -q da7589a382597e53f48dfd4880c8e0d56ea88565
echo '== part one'
mkdir -p new
cd new || exit 1
# It asks two questions, so it gets a terminal. Keys, each typed once its question is up: n Enter, Enter.
new='cargo lambda new s3-bucket-lister --template ../template --render-var lambda_runtime_version=1.5.1'
printf '$ %s\n' "${new}"
mkfifo keys
TERM=xterm-256color script -qfec "stty cols 100 rows 30; ${new}" screen.log <keys >/dev/null 2>&1 &
asking=$!
exec 3>keys
until_true 'the first question' grep -q 'HTTP function?' screen.log
printf 'n\r' >&3
until_true 'the second question' grep -q 'Event type' screen.log
printf '\r' >&3
wait "${asking}"
exec 3>&-
# what stays on the screen: each question with its answer
sed 's/\x1b\[[0-9;?]*[A-Za-z]/ /g' screen.log | tr '\r' '\n' | sed -n 's/ *$//; s/^ *>  */> /p'
printf '> keys: n enter\n> keys: enter\n'
printf '\n$ %s %s\n\n' cd s3-bucket-lister || exit 1
cd s3-bucket-lister || exit 1
cp "${here}/Makefile" . # the Makefile of this folder
printf '> edit: Makefile -> Makefile\n\n'
show ls -1 . src
strip='/cfg(test)/,$d; /^ *\/\//d'
printf "\$ sed '%s' src/generic_handler.rs\n" "${strip}"
sed "${strip}" src/generic_handler.rs
show cat Makefile
printf '$ make watch            # runs cargo lambda watch, in a second terminal\n\n'
make watch >"${here}/watch.log" 2>&1 &
server=$!
until_true 'the local server' curl -s -o /dev/null http://127.0.0.1:9000/
invoke
invoke
# the number of a request is new on every call
different="$(sed 's/}/}\n/g' "${here}/new/answers" | sort -u | grep -c req_id)"
if [ "${different}" -ne 2 ]; then
  echo 'the number did not change' >&2
  exit 1
fi
change='s/Command {}/Hello {}/'
printf "\$ sed -i '%s' src/generic_handler.rs\n\n" "${change}"
sed -i "${change}" src/generic_handler.rs
# make watch builds again; the shown call waits for that
until_true 'the rebuild' answers_with 'Hello hi'
invoke
kill "${server}" 2>/dev/null || true # the watch terminal is closed
wait "${server}" 2>/dev/null || true
server=''

echo '== part two'
show cargo add -q aws-config@1.15.0 aws-sdk-s3@1.167.0
show cat Cargo.toml
printf '> edit: steps/not-async.rs -> src/main.rs\n\n'
cp "${here}/steps/not-async.rs" src/main.rs
printf '$ cargo build 2>&1 | grep -m1 -A7 "^error"\n'
cargo build 2>&1 | grep -m1 -A7 '^error'
fix='s/^fn list_buckets/async fn list_buckets/'
printf "\n\$ sed -i '%s' src/main.rs\n\n" "${fix}"
sed -i "${fix}" src/main.rs
printf '$ rm -f src/generic_handler.rs   # our handler is in main.rs now\n\n'
rm -f src/generic_handler.rs
printf '$ make lint 2>&1 | tail -n 1\n'
if ! make lint >"${here}/lint.log" 2>&1; then
  cat "${here}/lint.log"
  exit 1
fi
tail -n 1 "${here}/lint.log"
printf '\n'
# moto plays S3 on this machine; the keys are made up and no account is used
aws() {
  docker run --rm --network host -e AWS_ENDPOINT_URL -e AWS_REGION -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY \
    amazon/aws-cli:2.38.5 "$@"
}
trap 'kill "${server:-none}" 2>/dev/null || true; docker rm -f s3-lister-moto >/dev/null 2>&1 || true' EXIT
docker run -d --name s3-lister-moto --network host motoserver/moto:5.2.7 -H 127.0.0.1 -p 15055 >/dev/null
export AWS_ENDPOINT_URL=http://127.0.0.1:15055 AWS_REGION=us-east-1 AWS_ACCESS_KEY_ID=local AWS_SECRET_ACCESS_KEY=local
printf '$ export AWS_ENDPOINT_URL=%s AWS_REGION=us-east-1 AWS_ACCESS_KEY_ID=local AWS_SECRET_ACCESS_KEY=local\n\n' \
  "${AWS_ENDPOINT_URL}"
until_true 'the local stand-in' aws s3 ls
show aws s3 mb s3://course-data
show aws s3 mb s3://course-logs
cargo build -q >&2
printf '$ make watch            # runs cargo lambda watch, in a second terminal\n\n'
make watch >"${here}/watch.log" 2>&1 &
server=$!
until_true 'the local server' curl -s -o /dev/null http://127.0.0.1:9000/
list='{"command": "list"}'
printf "\$ cargo lambda invoke --data-ascii '%s'\n" "${list}"
cargo lambda invoke --data-ascii "${list}" 2>/dev/null
printf '\n\n# the watch terminal says:\n'
grep -o 'found [0-9]* buckets' "${here}/watch.log"
delete='{"command": "delete"}'
printf "\n\$ cargo lambda invoke --data-ascii '%s'\n" "${delete}"
cargo lambda invoke --data-ascii "${delete}" 2>&1 || true
printf '\n'
kill "${server}" 2>/dev/null || true # the watch terminal is closed
wait "${server}" 2>/dev/null || true
server=''

echo '== part three'
printf '$ cargo lambda build --release --arm64 2>&1 | tail -n 1\n'
if ! cargo lambda build --release --arm64 >"${here}/build.log" 2>&1; then
  cat "${here}/build.log"
  exit 1
fi
tail -n 1 "${here}/build.log"
printf '\n$ file -b target/lambda/s3-bucket-lister/bootstrap | cut -d, -f1,2\n'
file -b target/lambda/s3-bucket-lister/bootstrap | cut -d, -f1,2
printf '\n> edit: policy.json -> policy.json\n\n'
cp "${here}/policy.json" .
show cat policy.json
show cat .gitignore
printf '$ git init -q && git add . && git status --short\n'
git init -q
git add .
git status --short
