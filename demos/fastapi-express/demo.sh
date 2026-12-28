#!/bin/sh
# Test, build and run the service on your own machine: first an image that forgets a file, then the
# repaired one. It needs Docker and curl; nothing goes to a cloud.
set -eu
cd "$(dirname "$0")" || exit 1
name=keywords-demo
trap 'docker rm -f "${name}" >/dev/null 2>&1 || true' EXIT
up() {
  curl -sf -o /dev/null --retry 60 --retry-delay 1 --retry-all-errors http://127.0.0.1:18082/health
}
ask() {
  printf '$ curl "localhost:18082/keywords?text=The+cat+is+on+the+mat"\n'
  curl -s -w '\nHTTP %{http_code}\n' 'http://127.0.0.1:18082/keywords?text=The+cat+is+on+the+mat'
}
start() {
  printf '$ docker build -f %s -t %s .\n' "$1" "${name}:$2"
  docker build -q -f "$1" -t "${name}:$2" . >/dev/null
  printf '$ docker run -d --name %s -p 18082:8080 %s\n' "${name}" "${name}:$2"
  docker run -d --name "${name}" -p 127.0.0.1:18082:8080 "${name}:$2" >/dev/null
  up
}

printf '$ pytest -q\n'
docker run --rm -v "${PWD}:/app:ro" -w /app -e PYTHONDONTWRITEBYTECODE=1 python:3.14.11-slim-trixie sh -c \
  'pip install -q --root-user-action=ignore -r requirements-test.txt >&2 && pytest -q -p no:cacheprovider'
start Dockerfile.broken broken
ask
printf '$ docker logs %s 2>&1 | grep Error:\n' "${name}"
docker logs "${name}" 2>&1 | grep 'Error:'
printf '$ docker rm -f %s\n' "${name}"
docker rm -f "${name}" >/dev/null
start Dockerfile fixed
ask
