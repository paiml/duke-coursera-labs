#!/bin/sh
# A PyTorch model behind FastAPI in a container: build it, run it, send it a picture, read its log.
set -eu
cd "$(dirname "$0")" || exit 1
trap 'docker rm -f pytorch-api >/dev/null 2>&1 || true' EXIT

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
quiet() {
  printf '$ %s\n\n' "$*"
  "$@" >/dev/null
}

quiet docker build -q -t pytorch-api .
quiet docker run -d --name pytorch-api -p 127.0.0.1:18081:8080 pytorch-api
n=0
while ! curl -sf -o /dev/null http://127.0.0.1:18081/openapi.json; do
  n=$((n + 1))
  if [ "${n}" -ge 90 ]; then
    docker logs pytorch-api >&2
    exit 1
  fi
  sleep 1
done
show curl -s http://127.0.0.1:18081/
printf '\n'
show curl -s -F file=@cat.jpg http://127.0.0.1:18081/predict
printf '\n'
show curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:18081/docs
printf '\n'
show docker logs pytorch-api
