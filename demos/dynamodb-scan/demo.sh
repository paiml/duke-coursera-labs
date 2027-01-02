#!/bin/sh
# A DynamoDB scan from the command line, against DynamoDB Local on your own machine: no account.
set -eu
cd "$(dirname "$0")" || exit 1
cli=amazon/aws-cli:2.38.5
db=amazon/dynamodb-local:3.3.2
net=scan-demo
trap 'docker rm -f scan-db >/dev/null 2>&1 || true; docker network rm "${net}" >/dev/null 2>&1 || true' EXIT

docker pull -q "${cli}" >/dev/null
docker pull -q "${db}" >/dev/null
docker network create "${net}" >/dev/null
docker run -d --name scan-db --network "${net}" "${db}" -jar DynamoDBLocal.jar -inMemory -sharedDb >/dev/null

# the AWS CLI in a container, pointed at the local database; the keys are made up, no account is used
aws_in() {
  docker run --rm -i --network "${net}" --entrypoint sh \
    -e AWS_ENDPOINT_URL_DYNAMODB=http://scan-db:8000 -e AWS_REGION=us-east-1 \
    -e AWS_ACCESS_KEY_ID=local -e AWS_SECRET_ACCESS_KEY=local "${cli}" "$@"
}
run() {
  docker run --rm -i --network "${net}" -v "${PWD}:/w:ro" -w /w --entrypoint sh \
    -e AWS_ENDPOINT_URL_DYNAMODB=http://scan-db:8000 -e AWS_REGION=us-east-1 \
    -e AWS_ACCESS_KEY_ID=local -e AWS_SECRET_ACCESS_KEY=local "${cli}" "$1" </dev/null
}
show() {
  printf '$ sh %s\n' "$1"
  run "$1" 2>&1
  printf '\n'
}

n=0
while ! aws_in -c 'aws dynamodb list-tables' </dev/null >/dev/null 2>&1; do
  n=$((n + 1))
  if [ "${n}" -ge 30 ]; then
    echo 'the local database did not answer' >&2
    exit 1
  fi
  sleep 1
done
printf '$ sh load.sh\n\n'
run load.sh >&2
show scan-customers.sh
show count-lisbon.sh
