#!/bin/sh
# The MySQL queries of the lesson on the Sakila sample database, in a pinned container with no network: no account.
# The two files are loaded with two typed commands, then one interactive mysql session runs queries.sql.
# The password is set in MYSQL_PWD and not shown, so `mysql -uroot` asks for none; on your own server type
# `mysql -uroot -p`.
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
# sum of 2 January 2027: the archive was packed again on 31 December 2026; its three files are the same as in public copies from May 2026
want="$(cut -d ' ' -f 1 sakila.sha256)"
have="$(sha256sum "${work}/sakila-db.tar.gz" | cut -d ' ' -f 1)"
test "${have}" = "${want}"
tar -C "${work}" -xzf "${work}/sakila-db.tar.gz"
chmod -R a+rX "${work}"
# a password for a throwaway server that nothing outside the container can reach
# MYSQL_PWD is given to each command below, not to the container: the image's own setup must run without it
docker run -d --name "${name}" --network none -e MYSQL_ROOT_PASSWORD=demo-only \
  -v "${work}/sakila-db:/sakila:ro" "${image}" >/dev/null
# the server that makes the database listens on no port; this answers only when the final server is up
tries=0
until docker exec -e MYSQL_PWD=demo-only mysql-queries-demo mysqladmin -uroot --protocol=TCP ping >/dev/null 2>&1; do
  tries=$((tries + 1))
  if test "${tries}" -gt 150; then
    docker logs --tail 20 mysql-queries-demo >&2
    exit 1
  fi
  sleep 2
done
printf '$ mysql -uroot < sakila-schema.sql\n'
docker exec -e MYSQL_PWD=demo-only -w /sakila mysql-queries-demo sh -c 'mysql -uroot < sakila-schema.sql'
printf '$ mysql -uroot < sakila-data.sql\n'
docker exec -e MYSQL_PWD=demo-only -w /sakila mysql-queries-demo sh -c 'mysql -uroot < sakila-data.sql'
# One session in a terminal. A line is sent when the prompt for it is up.
printf '$ mysql -uroot\n'
log="${work}/screen.log" keys="${work}/keys"
mkfifo "${keys}"
session_command='stty cols 250 rows 50; docker exec -it -e TERM=dumb -e MYSQL_PWD=demo-only mysql-queries-demo mysql -uroot'
# a session that never ends must fail, not hang
timeout 600 script -qfec "${session_command}" "${log}" <"${keys}" >/dev/null 2>&1 &
session=$!
exec 3>"${keys}"
# wait_prompts N: until the screen has shown the prompt N times
wait_prompts() {
  n=0
  until test "$(grep --only-matching 'mysql> ' "${log}" 2>/dev/null | wc -l)" -ge "$1"; do
    n=$((n + 1))
    if test "${n}" -gt 300; then
      cat "${log}" >&2
      exit 1
    fi
    sleep 0.2
  done
}
sent=0
while IFS= read -r line; do
  sent=$((sent + 1))
  wait_prompts "${sent}"
  printf '%s\r' "${line}" >&3
done <queries.sql
wait "${session}"
exec 3>&-
# the session as it stood on the screen; each prompt with its line is written as the text that was typed
sed 's/\x1b\[[0-9;?]*[A-Za-z]//g; s/\r//g' "${log}" | sed -n '/^mysql> /,$p' | sed '/^Script done/d; s/^mysql> /> text: /'
