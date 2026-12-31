#!/bin/sh
# wait.sh healthy|dag|runs : ask every 2 seconds until Airflow is there. The search patterns stand in the *.pat files.
set -eu
there() {
  case "$1" in
    healthy) curl -sf http://127.0.0.1:8080/api/v2/monitor/health 2>/dev/null | grep -qE -f ready.pat ;;
    dag) airflow dags list 2>/dev/null | grep -q daily_hello ;;
    # one run that the schedule made at unpause, three that the backfill made
    runs) test "$(airflow dags list-runs daily_hello --output plain 2>/dev/null | grep -c success || true)" -ge 4 ;;
    *) exit 2 ;;
  esac
}
left=150
until there "$1"; do
  left=$((left - 1))
  if test "${left}" -le 0; then
    # what Airflow says it has, so that a red run can be read
    echo "gave up: $1" >&2
    airflow dags list-runs daily_hello --output plain >&2 || true
    tail -n 40 /root/standalone.log >&2 || true
    exit 1
  fi
  sleep 2
done
