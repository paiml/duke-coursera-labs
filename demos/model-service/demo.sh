#!/bin/sh
# A model as a service: train it while the image is built, test the container here, push it to a registry
# and run exactly what the registry holds. The registry stands in for Amazon ECR. No account.
set -eu
cd "$(dirname "$0")" || exit 1
image=localhost:18432/iris-service:1
url=http://127.0.0.1:8080
trap 'docker rm -f iris-service iris-registry >/dev/null 2>&1' EXIT

ask() {
  printf '$ curl -s %s/predict -H "Content-Type: application/json" \\\n    -d %s\n' "${url}" "'$1'"
  curl -s "${url}/predict" -H "Content-Type: application/json" -d "$1"
  printf '\n\n'
}
serve() {
  docker run -d -q --name iris-service -p 127.0.0.1:8080:8080 "${image}" >/dev/null
  curl -sf -o /dev/null --retry 60 --retry-delay 1 --retry-all-errors "${url}/docs"
}

docker build -q -t "${image}" . >/dev/null
printf '$ docker build -t %s .\n\n' "${image}"
printf '$ docker run --rm %s python train.py\n' "${image}"
docker run --rm "${image}" python train.py
printf '\n$ docker run -d --name iris-service -p 8080:8080 %s\n\n' "${image}"
serve
ask '{"petal_length": 1.4, "petal_width": 0.2}'
ask '{"petal_length": 4.7, "petal_width": 1.4}'
ask '{"petal_length": 6.0, "petal_width": 2.5}'
printf '$ docker run -d --name iris-registry -p 18432:5000 registry:3\n\n'
docker run -d -q --name iris-registry -p 127.0.0.1:18432:5000 registry:3 >/dev/null
curl -sf -o /dev/null --retry 30 --retry-delay 1 --retry-all-errors http://127.0.0.1:18432/v2/
docker push -q "${image}" >/dev/null
printf '$ docker push %s\n\n' "${image}"
docker rm -f iris-service >/dev/null
docker rmi "${image}" >/dev/null
docker pull -q "${image}" >/dev/null
# the first container still holds the port and the name: it has to go before the pulled image can start
printf '$ docker rm -f iris-service\n$ docker rmi %s\n$ docker pull %s\n$ docker run -d --name iris-service -p 8080:8080 %s\n\n' \
  "${image}" "${image}" "${image}"
serve
ask '{"petal_length": 4.7, "petal_width": 1.4}'
