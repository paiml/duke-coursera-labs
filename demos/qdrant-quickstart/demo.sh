#!/bin/sh
# Qdrant's quick start over its REST API: start the server, make a collection, add points, search, search with a filter.
# The server runs on this machine only: it has no password, so its port is bound to 127.0.0.1.
set -eu
cd "$(dirname "$0")" || exit 1
image=qdrant/qdrant:v1.21.0
api=localhost:6333/collections/test_collection

# call METHOD URL BODYFILE FILTER : one REST call, the answer cut to what the lesson talks about
call() {
  printf "$ curl -s -X %s '%s' -H 'Content-Type: application/json' -d @%s | jq -c '%s'\n" "$1" "$2" "$3" "$4"
  curl -s -X "$1" "$2" -H 'Content-Type: application/json' -d "@$3" | jq -c "$4"
  printf '\n'
}

printf '$ docker pull -q %s\n' "${image}"
docker pull -q "${image}"
printf '\n$ docker run -d --rm --name qdrant-demo -p 127.0.0.1:6333:6333 %s\n' "${image}"
docker run -d --rm --name qdrant-demo -p 127.0.0.1:6333:6333 "${image}"
trap 'docker stop qdrant-demo >/dev/null 2>&1 || true' EXIT
printf '\n'

n=0
while ! curl -s -f -o /dev/null http://localhost:6333/readyz; do
  n=$((n + 1))
  if [ "${n}" -ge 60 ]; then
    echo "the server did not come up" >&2
    exit 1
  fi
  sleep 1
done

call PUT "${api}" create.json '{result, status}'
call PUT "${api}/points?wait=true" points.json '{result, status}'
call POST "${api}/points/query" search.json '.result.points[]'
call POST "${api}/points/query" filtered.json '.result.points[]'

printf '$ docker stop qdrant-demo\n'
docker stop qdrant-demo
