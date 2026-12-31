#!/bin/sh
# First steps with Kiro CLI that need no sign-in, then AWS command line tasks against a local stand-in.
set -eu
cd "$(dirname "$0")" || exit 1
image=mcr.microsoft.com/devcontainers/python:3.14
cli=amazon/aws-cli:2.38.5
moto=motoserver/moto:5.2.7
trap 'docker rm -f kiro-aws-moto >/dev/null 2>&1 || true' EXIT

docker pull -q "${image}" >/dev/null
docker pull -q "${cli}" >/dev/null
docker pull -q "${moto}" >/dev/null
tar -cf - . | docker run --rm -i --network host -u vscode "${image}" \
  bash -c "mkdir -p ~/files && tar -C ~/files -xf - && bash ~/files/inside.sh"

# moto plays S3 and DynamoDB on this machine; the keys are made up and no account is used
docker run -d --name kiro-aws-moto --network host "${moto}" -H 127.0.0.1 -p 15056 >/dev/null
aws_in() {
  docker run --rm -i --network host -v "${PWD}:/w:ro" --entrypoint sh \
    -e AWS_ENDPOINT_URL=http://127.0.0.1:15056 -e AWS_REGION=us-east-1 \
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
