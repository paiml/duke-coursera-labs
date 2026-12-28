#!/bin/sh
# First steps with Kiro CLI that need no sign-in, then AWS command line tasks against a local stand-in.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.14
cli=amazon/aws-cli:2.38.5
moto=motoserver/moto:5.2.7
net=kiro-aws-demo
trap 'docker rm -f kiro-aws-moto >/dev/null 2>&1 || true; docker network rm "${net}" >/dev/null 2>&1 || true' EXIT

docker pull -q "${image}" >/dev/null
docker pull -q "${cli}" >/dev/null
docker pull -q "${moto}" >/dev/null
tar -cf - . | docker run --rm -i -u vscode "${image}" \
  bash -c "mkdir -p ~/files && tar -C ~/files -xf - && bash ~/files/inside.sh"

# moto plays S3 and DynamoDB on this machine; the keys are made up and no account is used
docker network create "${net}" >/dev/null
docker run -d --name kiro-aws-moto --network "${net}" --network-alias moto "${moto}" >/dev/null
aws_in() {
  docker run --rm -i --network "${net}" -v "${PWD}:/w:ro" --entrypoint sh \
    -e AWS_ENDPOINT_URL=http://moto:5000 -e AWS_REGION=us-east-1 \
    -e AWS_ACCESS_KEY_ID=local -e AWS_SECRET_ACCESS_KEY=local "${cli}" "$@" </dev/null
}
n=0
while ! aws_in -c 'aws s3 ls' >/dev/null 2>&1; do
  n=$((n + 1))
  if [ "${n}" -ge 30 ]; then
    echo 'the local stand-in did not answer' >&2
    exit 1
  fi
  sleep 1
done
aws_in /w/tasks.sh
