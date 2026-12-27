#!/bin/sh
# The function in the AWS Lambda runtime image, on this machine: no account, nothing in the cloud.
set -eu
cd "$(dirname "$0")" || exit 1
image=public.ecr.aws/lambda/python:3.14
url=http://localhost:9000/2015-03-31/functions/function/invocations

call() {
  printf '$ curl -s -X POST %s -d @%s\n' "${url}" "$1"
  curl -s -X POST "${url}" -d "@$1"
  printf '\n\n'
}

docker pull -q "${image}" >/dev/null
printf '$ docker run -d --rm --name lambda-demo -p 127.0.0.1:9000:8080 -v "$PWD:/var/task:ro" %s lambda_function.lambda_handler\n' "${image}"
docker run -d --rm --name lambda-demo -p 127.0.0.1:9000:8080 -v "${PWD}:/var/task:ro" "${image}" lambda_function.lambda_handler
trap 'docker stop lambda-demo >/dev/null 2>&1 || true' EXIT
printf '\n'

n=0
while ! curl -s -o /dev/null http://localhost:9000; do
  n=$((n + 1))
  if [ "${n}" -ge 60 ]; then
    echo "the runtime did not come up" >&2
    exit 1
  fi
  sleep 1
done
call add.json
call missing.json

printf '$ docker stop lambda-demo\n'
docker stop lambda-demo
