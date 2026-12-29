#!/bin/sh
# The kind of command an assistant proposes for AWS tasks, run here against a local stand-in.
set -eu
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
cp -r "$(dirname "$0")/data" "${work}/"
cd "${work}" || exit 1
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show 'ls data'
# the address of the stand-in, so that no command here talks to AWS
printf '$ export AWS_ENDPOINT_URL=%s\n\n' http://127.0.0.1:15056
export AWS_ENDPOINT_URL=http://127.0.0.1:15056
show 'aws s3 mb s3://course-reports'
show 'aws s3 ls | cut -d" " -f3'
show 'aws s3 cp data s3://course-reports/data --recursive --dryrun | sort'
show 'aws s3 cp data s3://course-reports/data --recursive --no-progress | sort'
show 'aws s3 ls s3://course-reports --recursive --human-readable'
show 'aws dynamodb create-table --table-name music --attribute-definitions AttributeName=artist,AttributeType=S --key-schema AttributeName=artist,KeyType=HASH --billing-mode PAY_PER_REQUEST --query TableDescription.TableStatus --output text'
show 'aws dynamodb list-tables --output text'
show "aws dynamodb put-item --table-name music --item 'artist={S=Nina},title={S=Sinnerman}'"
show "aws dynamodb scan --table-name music --query 'Items[].[artist.S, title.S]' --output text"
