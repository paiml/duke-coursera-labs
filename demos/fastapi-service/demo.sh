#!/bin/sh
# Test, build, run and call the service; push it to a registry; change one line and ship it again.
# The registry runs on your own machine and stands in for Amazon ECR. No account.
set -eu
cd "$(dirname "$0")" || exit 1
image=localhost:18432/fastapi-service
work="$(mktemp -d)"
cp main.py test_main.py requirements.txt requirements-dev.txt Makefile Dockerfile "${work}/"
trap 'docker rm -f fastapi-service fastapi-registry >/dev/null 2>&1; rm -rf "${work:?}"' EXIT

show() {
  printf '$ %s\n' "$*"
  "$@"
  printf '\n'
}
up() {
  curl -sf -o /dev/null --retry 60 --retry-delay 1 --retry-all-errors http://127.0.0.1:8080/
}
release() {
  docker build -q -t "${image}:$1" "${work}" >/dev/null
  docker push -q "${image}:$1" >/dev/null
  docker rm -f fastapi-service >/dev/null 2>&1 || true
  docker rmi "${image}:$1" >/dev/null
  docker run -d -q --name fastapi-service -p 127.0.0.1:8080:8080 "${image}:$1" >/dev/null
  up
  printf '$ docker build -t %s:%s .\n$ docker push %s:%s\n' "${image}" "$1" "${image}" "$1"
  # version 1 still holds the port: it has to go before version 2 can start
  [ "$1" = 1 ] || printf '$ docker rm -f fastapi-service\n'
  # without the local copy, the run fetches the image from the registry
  printf '$ docker rmi %s:%s\n' "${image}" "$1"
  printf '$ docker run -d --name fastapi-service -p 8080:8080 %s:%s\n\n' "${image}" "$1"
}
call() {
  printf '$ curl -s http://127.0.0.1:8080%s\n' "$1"
  curl -s "http://127.0.0.1:8080$1"
  printf '\n\n'
}

docker run --rm -v "${work}:/src:ro" python:3.14.11-slim-trixie sh -c '
  cp -r /src /t && cd /t && apt-get update -qq >/dev/null 2>&1 && apt-get install -qq -y make >/dev/null 2>&1
  make install >/dev/null 2>&1
  printf "\$ make lint test\n"
  make lint test' >"${work}/make.out"
printf '$ cat Makefile\n'
cat Makefile
printf '\n'
cat "${work}/make.out"
printf '\n'
printf '$ docker run -d --name fastapi-registry -p 18432:5000 registry:3\n\n'
docker run -d -q --name fastapi-registry -p 127.0.0.1:18432:5000 registry:3 >/dev/null
sleep 2

release 1
call /
call /add/2/2
printf '%s\n' '$ curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8080/docs'
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/docs
printf '\n'
sed -i 's/^GREETING = "hello"$/GREETING = "hello, version two"/' "${work}/main.py"
printf '$ grep ^GREETING main.py\n'
grep '^GREETING' "${work}/main.py"
printf '\n'
release 2
call /
show curl -s http://127.0.0.1:18432/v2/fastapi-service/tags/list
