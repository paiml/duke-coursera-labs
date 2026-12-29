#!/bin/sh
# Setup that a film does not show, for a recording in the bare MySQL image: the two Sakila files and a server.
set -eu
want="$(cut -d ' ' -f 1 sakila.sha256)"
curl -sSfL -o sakila-db.tar.gz https://downloads.mysql.com/docs/sakila-db.tar.gz
have="$(sha256sum sakila-db.tar.gz | cut -d ' ' -f 1)"
test "${have}" = "${want}"
tar -xzf sakila-db.tar.gz
cp sakila-db/sakila-schema.sql sakila-db/sakila-data.sql .
# the image's own setup must run without MYSQL_PWD; the typed commands use it
env -u MYSQL_PWD MYSQL_ROOT_PASSWORD=demo-only docker-entrypoint.sh mysqld >mysqld.log 2>&1 &
tries=0
until mysqladmin -uroot --protocol=TCP ping >/dev/null 2>&1; do
  tries=$((tries + 1))
  if test "${tries}" -gt 150; then
    tail -20 mysqld.log >&2
    exit 1
  fi
  sleep 2
done
