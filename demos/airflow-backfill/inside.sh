#!/bin/sh
# Runs in the container, with no network: start Airflow, look at it, run a backfill.
# The search patterns stand in the *.pat files.
set -eu
cd /demo || exit 1
logs=/root/airflow/logs
url=http://127.0.0.1:8080
say() { printf '$ %s\n' "$*"; }
# wait_for SECONDS_STEPS COMMAND... : repeat every 2 seconds until the command is true
wait_for() {
  left=$1
  shift
  until "$@"; do
    left=$((left - 1))
    if test "${left}" -le 0; then
      echo "gave up: $*" >&2
      exit 1
    fi
    sleep 2
  done
}
healthy() { curl -sf "${url}/api/v2/monitor/health" 2>/dev/null | grep -qE -f ready.pat; }
dag_seen() { airflow dags list 2>/dev/null | grep -q daily_hello; }
# one run that the schedule made at unpause, three that the backfill made
four_runs() {
  runs=$(airflow dags list-runs daily_hello -o plain 2>/dev/null | grep -c success || true)
  test "${runs}" -ge 4
}

say 'pip install "apache-airflow==3.4.1" --constraint ".../constraints-3.4.1/constraints-3.12.txt"'
say airflow version
airflow version 2>/dev/null | tail -n 1
say airflow webserver
airflow webserver 2>&1 | grep -o 'Command .* above\.'

say 'airflow standalone &'
airflow standalone >/root/standalone.log 2>&1 &
wait_for 150 healthy
say "curl -s ${url}/api/v2/monitor/health"
curl -s "${url}/api/v2/monitor/health" | grep -oE -f health.pat
say "curl -s ${url}/ | grep -o -f title.pat"
curl -s "${url}/" | grep -o -f title.pat

wait_for 60 dag_seen
say airflow dags unpause daily_hello
airflow dags unpause daily_hello >/dev/null 2>&1

# Airflow logs to standard output; its log lines are not part of the answers.
dry_run() {
  say "airflow backfill create --dag-id daily_hello --from-date 2026-03-01 --to-date $1 --dry-run"
  airflow backfill create --dag-id daily_hello --from-date 2026-03-01 --to-date "$1" --dry-run 2>/dev/null |
    sed -n '/Runs to be attempted/,$p' | grep -v -f log-lines.pat || true
}
dry_run 2026-03-03
say "airflow backfill create --dag-id daily_hello --from-date 2026-03-01 --to-date 2026-03-03 | grep -c 'Created backfill Dag run'"
airflow backfill create --dag-id daily_hello --from-date 2026-03-01 --to-date 2026-03-03 2>&1 | grep -c 'Created backfill Dag run'

wait_for 90 four_runs
say "airflow dags list-runs daily_hello -o plain | grep backfill | awk '{print \$2, \$3}' | sort"
airflow dags list-runs daily_hello -o plain 2>/dev/null | grep backfill | awk '{print $2, $3}' | sort

dry_run 2026-03-05
say airflow dags backfill daily_hello
airflow dags backfill daily_hello 2>&1 | grep -o 'Command .* above\.'

say "grep -rhoE -f task.pat ${logs} | sort | uniq -c"
grep -rhoE -f task.pat "${logs}" | sort | uniq -c
say airflow dags test daily_hello 2026-03-01
airflow dags test daily_hello 2026-03-01 2>&1 | grep '^Hi '
