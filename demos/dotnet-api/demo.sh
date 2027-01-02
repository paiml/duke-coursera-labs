#!/bin/sh
# A C# web service on .NET 10: build it in a container, run it, call it, read its log.
set -eu
cd "$(dirname "$0")" || exit 1
trap 'docker rm -f dotnet-api >/dev/null 2>&1 || true' EXIT

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
quiet() {
  printf '$ %s\n\n' "$*"
  "$@" >/dev/null
}

quiet docker build -q -t dotnet-api .
quiet docker run -d --name dotnet-api -p 127.0.0.1:18082:8080 dotnet-api
n=0
while ! curl -sf -o /dev/null http://127.0.0.1:18082/; do
  n=$((n + 1))
  if [ "${n}" -ge 60 ]; then
    docker logs dotnet-api >&2
    exit 1
  fi
  sleep 1
done
show curl -s http://127.0.0.1:18082/
printf '\n'
show curl -s http://127.0.0.1:18082/hello/Bob
printf '\n'
printf '$ docker exec dotnet-api dotnet --list-runtimes | cut -d" " -f1,2\n'
docker exec dotnet-api dotnet --list-runtimes | cut -d' ' -f1,2
printf '\n'
show docker logs dotnet-api
