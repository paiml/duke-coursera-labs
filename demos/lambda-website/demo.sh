#!/bin/sh
# A website made of one function, on this machine: in the AWS Lambda runtime image, then behind a
# small local gateway that a browser can open. No account, nothing in the cloud.
set -eu
cd "$(dirname "$0")" || exit 1
image=public.ecr.aws/lambda/python:3.14
url=http://localhost:9000/2015-03-31/functions/function/invocations
page=http://127.0.0.1:8000/

# wait_for URL : until something answers there
wait_for() {
  n=0
  while ! curl -s -o /dev/null "$1"; do
    n=$((n + 1))
    if [ "${n}" -ge 60 ]; then
      echo "nothing answers at $1" >&2
      exit 1
    fi
    sleep 1
  done
}

docker pull -q "${image}" >/dev/null
printf '$ docker run -d --rm --name website-demo -p 127.0.0.1:9000:8080 -v "$PWD:/var/task:ro" %s lambda_function.lambda_handler\n' "${image}"
docker run -d --rm --name website-demo -p 127.0.0.1:9000:8080 -v "${PWD}:/var/task:ro" "${image}" lambda_function.lambda_handler
trap 'docker stop website-demo >/dev/null 2>&1 || true' EXIT
wait_for http://localhost:9000
printf '\n$ curl -s -X POST %s -d @get.json\n' "${url}"
curl -s -X POST "${url}" -d @get.json
printf '\n\n$ docker stop website-demo\n'
docker stop website-demo

printf '\n$ python3 serve.py &\n'
python3 serve.py &
server=$!
trap 'kill "${server}" 2>/dev/null || true' EXIT
wait_for "${page}"
printf '\n$ curl -si %s\n' "${page}"
curl -si "${page}" | tr -d '\r'
sleep 1
printf '\n\n$ curl -s %s\n' "${page}"
curl -s "${page}"
printf '\n'
