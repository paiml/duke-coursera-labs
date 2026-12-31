#!/bin/sh
# wait.sh healthy : poll every 2 seconds until Airflow reports all components healthy.
set -eu
there() {
  case "$1" in
    healthy) curl -sf http://127.0.0.1:8080/api/v2/monitor/health 2>/dev/null | grep -qE -f ready.pat ;;
    *) exit 2 ;;
  esac
}
left=150
until there "$1"; do
  left=$((left - 1))
  if test "${left}" -le 0; then
    echo "gave up: $1" >&2
    tail -n 40 /root/standalone.log >&2 || true
    exit 1
  fi
  sleep 2
done
