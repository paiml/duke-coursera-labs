#!/bin/sh
# wait.sh healthy : poll every 2 seconds until Airflow reports all four components healthy and prints the admin password.
set -eu
there() {
  case "$1" in
    healthy)
      healthy_count="$(curl -sf -m 5 http://127.0.0.1:8080/api/v2/monitor/health 2>/dev/null | grep -oE -f ready.pat | wc -l || true)"
      test "${healthy_count}" -eq 4 && grep -q "Password for user 'admin'" /root/standalone.log 2>/dev/null
      ;;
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
