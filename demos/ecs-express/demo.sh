#!/bin/sh
# The life of a container service, on your own machine: build, run, call, read the log, ship a new
# version, delete. Then the fields that the AWS request takes, printed without any account.
set -eu
cd "$(dirname "$0")" || exit 1
cli=amazon/aws-cli:2.38.5
trap 'docker rm -f express-hello >/dev/null 2>&1 || true' EXIT

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
quiet() {
  printf '$ %s\n\n' "$*"
  "$@" >/dev/null
}
up() {
  n=0
  while ! curl -sf -o /dev/null http://127.0.0.1:18080/health; do
    n=$((n + 1))
    if [ "${n}" -ge 60 ]; then
      echo 'no answer on port 18080' >&2
      exit 1
    fi
    sleep 1
  done
}

docker pull -q "${cli}" >/dev/null
quiet docker build -q -t express-hello:1 .
quiet docker run -d --name express-hello -p 127.0.0.1:18080:8080 express-hello:1
up
show curl -s http://127.0.0.1:18080/
printf '\n'
show docker logs express-hello
quiet docker build -q --build-arg VERSION=2 -t express-hello:2 .
quiet docker rm -f express-hello
quiet docker run -d --name express-hello -p 127.0.0.1:18080:8080 express-hello:2
up
show curl -s http://127.0.0.1:18080/
printf '\n'
quiet docker rm -f express-hello

printf '$ aws ecs create-express-gateway-service --generate-cli-skeleton | jq -r "keys_unsorted[]"\n'
docker run --rm "${cli}" ecs create-express-gateway-service --generate-cli-skeleton | jq -r 'keys_unsorted[]'
