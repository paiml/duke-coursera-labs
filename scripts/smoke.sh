#!/bin/sh
# Walk each lab the way a learner does: a new environment, then the commands from the lab text.
# Use: sh scripts/smoke.sh [lab ...]
set -eu

WORK="$(mktemp -d)"
SERVER=''

stop() {
  if [ -n "${SERVER}" ]; then
    kill "${SERVER}" || true
    wait "${SERVER}" || true
    SERVER=''
  fi
}

finish() {
  stop
  rm -rf "${WORK:?}"
}
trap finish EXIT INT TERM
cp -R labs/. "${WORK}/"

ask() {
  curl --silent --show-error --fail --retry 60 --retry-delay 1 --retry-connrefused "$1"
}

expect() {
  case "$2" in
    *"$1"*) ;;
    *)
      echo "smoke: want '$1' in: $2" >&2
      exit 1
      ;;
  esac
}

change_service() {
  if make test; then
    echo 'smoke: the starter test must fail' >&2
    exit 1
  fi
  sed 's/5: "dimes"/5: "quarters"/' test_app.py >repaired.py
  mv repaired.py test_app.py
  make lint test
  python3 app.py &
  SERVER=$!
  expect 'quarters' "$(ask 'http://127.0.0.1:5000/change/1/34')"
}

change_tool() {
  make lint test
  expect 'quarters: 5' "$(./app.py --amount 1.34)"
}

load_test() {
  make lint
  python3 app.py &
  SERVER=$!
  expect 'Hello, World!' "$(ask 'http://127.0.0.1:5000/')"
  locust -H 'http://127.0.0.1:5000' -f locustfile.py --headless -u 2 -r 2 -t 5s
}

csv_tool() {
  make lint test
  expect '3.075' "$(./csvcli.py cvsops --file ext/nba-2017.csv --groupby AGE --applyname SALARY_MILLIONS --func npmedian)"
}

prediction_service() {
  make train lint test
  python3 app.py &
  SERVER=$!
  expect 'Prediction' "$(ask 'http://127.0.0.1:5000/')"
  expect 'prediction' "$(./make_predict.sh)"
}

mlflow_project() {
  make explore
  python3 -m mlflow server --backend-store-uri 'sqlite:///mlflow.db' --default-artifact-root ./artifacts --host 127.0.0.1 --port 5000 &
  SERVER=$!
  expect 'OK' "$(ask 'http://127.0.0.1:5000/health')"
  expect 'version 1' "$(make register)"
  make serve &
  ask 'http://127.0.0.1:5001/ping'
  expect 'predictions' "$(./serve/ask.sh)"
  pkill -f 'port 5001' || true
}

regex_search() {
  expect '102 words' "$(grep -o -i -w sun mobydick.txt | wc -l) words"
  expect '180 matches' "$(grep -o -i sun mobydick.txt | wc -l) matches"
  expect ' the' "$(tr ' ' '\n' <mobydick.txt | sort | uniq -c | sort -gr | sed -n 1,3p)"
}

reverse_string() {
  expect '3-biz: zib' "$(./reverse.sh foo bar biz)"
  expect '9-Racecar: racecaR' "$(./palindromes.sh | xargs ./reverse.sh)"
  test "$(./reverse.sh one | wc -l)" -eq 1
}

# A lab without Python packages.
walk_shell() {
  echo "== $1"
  cd "${WORK}/$1" || exit 1
  "$2"
  echo "ok smoke $1"
}

walk() {
  echo "== $1"
  cd "${WORK}/$1" || exit 1
  python3 -m venv .venv
  . .venv/bin/activate
  make install
  "$2"
  stop
  deactivate
  echo "ok smoke $1"
}

for lab in ${*:-change_service change_tool load_test csv_tool prediction_service mlflow_project regex_search reverse_string}; do
  case "${lab}" in
    change_service) walk flask-change-microservice change_service ;;
    change_tool) walk python-click-cli-cookbook change_tool ;;
    load_test) walk docker-flask-locust load_test ;;
    csv_tool) walk python-data-engineering-cookbook csv_tool ;;
    prediction_service) walk flask-ml-azure-serverless prediction_service ;;
    mlflow_project) walk mlflow-project mlflow_project ;;
    regex_search) walk_shell regex-search regex_search ;;
    reverse_string) walk_shell reverse-string reverse_string ;;
    *)
      echo "smoke: no such lab: ${lab}" >&2
      exit 2
      ;;
  esac
done
