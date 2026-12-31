#!/bin/sh
# Runs in the container: create a venv, install Airflow 3.4.1 with its constraints file,
# check the CLI and removed webserver message, start standalone, and verify the web UI and health endpoint.
set -eu
cd /demo || exit 1

# show LINE: print the line and run exactly that line
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | bash
}

show 'python --version'
show 'python -m venv .venv'
# run in this shell, not through show: what these two set must stay set for the lines after them
printf '$ %s\n' '. .venv/bin/activate'
# shellcheck disable=SC1091
. .venv/bin/activate
show '.venv/bin/pip install -q --disable-pip-version-check "apache-airflow==3.4.1" --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-3.4.1/constraints-3.12.txt"'
show '.venv/bin/airflow version 2>/dev/null | tail -n 1'
show ".venv/bin/airflow webserver 2>&1 | grep -o 'Command .* above\.'"
printf '$ %s\n' 'export AIRFLOW__CORE__LOAD_EXAMPLES=False'
export AIRFLOW__CORE__LOAD_EXAMPLES=False
show '.venv/bin/airflow standalone >/root/standalone.log 2>&1 &'
show 'sh wait.sh healthy'
show "grep -m 1 \"Password for user 'admin'\" /root/standalone.log"
show 'curl -s http://127.0.0.1:8080/ | grep -o -f title.pat'
show 'curl -s http://127.0.0.1:8080/api/v2/monitor/health | grep -oE -f health.pat'
