#!/bin/sh
# The MySQL queries of the lesson on the Sakila sample database, in a pinned container with no network: no account.
set -eu
cd "$(dirname "$0")" || exit 1
image=mysql:8.4
name=mysql-queries-demo
work="$(mktemp -d)"
stop() {
  docker rm -f -v "${name}" >/dev/null 2>&1 || true
  rm -rf "${work:?}"
}
trap stop EXIT
curl -sSfL -o "${work}/sakila-db.tar.gz" https://downloads.mysql.com/docs/sakila-db.tar.gz
want="$(cut -d ' ' -f 1 sakila.sha256)"
have="$(sha256sum "${work}/sakila-db.tar.gz" | cut -d ' ' -f 1)"
test "${have}" = "${want}"
tar -C "${work}" -xzf "${work}/sakila-db.tar.gz"
# the image loads every file in this folder, in this order, when it makes its database
mkdir -p "${work}/init"
cp "${work}/sakila-db/sakila-schema.sql" "${work}/init/1-schema.sql"
cp "${work}/sakila-db/sakila-data.sql" "${work}/init/2-data.sql"
chmod -R a+rX "${work}"
# a password for a throwaway server that nothing outside the container can reach
docker run -d --name "${name}" --network none -e MYSQL_ROOT_PASSWORD=demo-only \
  -v "${work}/init:/docker-entrypoint-initdb.d:ro" "${image}" >/dev/null
# the server that loads the files listens on no port; this answers only when the final server is up
tries=0
until docker exec -e MYSQL_PWD=demo-only mysql-queries-demo mysqladmin -uroot --protocol=TCP ping >/dev/null 2>&1; do
  tries=$((tries + 1))
  if test "${tries}" -gt 150; then
    docker logs --tail 20 mysql-queries-demo >&2
    exit 1
  fi
  sleep 2
done
while IFS= read -r query; do
  printf 'mysql> %s\n' "${query}"
  docker exec -e MYSQL_PWD=demo-only mysql-queries-demo mysql -uroot --protocol=TCP --table sakila -e "${query}"
done <queries.sql
