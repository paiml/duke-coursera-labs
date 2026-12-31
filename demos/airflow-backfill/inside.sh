#!/bin/sh
# Runs in the container, with no network: start Airflow, look at it, run a backfill. Every line is printed as it
# is typed, then run. The search patterns stand in the *.pat files.
set -eu
cd /demo || exit 1
# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | bash
}
dry="airflow backfill create --dag-id daily_hello --from-date 2026-03-01 --to-date"
show 'cat Dockerfile'
show 'airflow version 2>/dev/null | tail -n 1'
show "airflow webserver 2>&1 | grep -o 'Command .* above\.'"
show 'pg_ctlcluster 15 main start'
show 'airflow standalone >/root/standalone.log 2>&1 &'
show 'sh wait.sh healthy'
show 'curl -s http://127.0.0.1:8080/api/v2/monitor/health | grep -oE -f health.pat'
show 'curl -s http://127.0.0.1:8080/ | grep -o -f title.pat'
show 'sh wait.sh dag'
show 'airflow dags unpause daily_hello >/dev/null 2>&1'
# Airflow writes log lines to standard output; they are not part of the answer
show "${dry} 2026-03-03 --dry-run 2>/dev/null | sed -n '/Runs to be attempted/,\$p' | grep -v -f log-lines.pat"
# standard error is not counted, so that a refused backfill is seen in the log of a red run
show "${dry} 2026-03-03 | grep -c 'Created backfill Dag run'"
show 'sh wait.sh runs'
show "airflow dags list-runs daily_hello -o plain 2>/dev/null | grep backfill | awk '{print \$2, \$3}' | sort"
show "${dry} 2026-03-05 --dry-run 2>/dev/null | sed -n '/Runs to be attempted/,\$p' | grep -v -f log-lines.pat"
show "airflow dags backfill daily_hello 2>&1 | grep -o 'Command .* above\.'"
show "grep -rhoE -f task.pat /root/airflow/logs | sort | uniq -c"
# dags test makes a run of its own; unless the DAG is paused, the scheduler takes tasks of that run and their
# lines are not printed here
show 'airflow dags pause daily_hello >/dev/null 2>&1'
show "airflow dags test daily_hello 2026-03-01 2>&1 | grep '^Hi '"
