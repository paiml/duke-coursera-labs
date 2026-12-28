#!/bin/sh
# Inside the container: the lesson's commands, each with what it prints.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode
verb=source

# run SHOWN COMMAND... : the line a learner types, what it prints, and a failure
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  case "${status}" in
    0) ;;
    *) printf '[exit %s]\n' "${status}" ;;
  esac
  printf '\n'
}
freeze() { pip freeze >requirements.txt; }
ask() { curl -s "http://127.0.0.1:5000$1"; }

mkdir -p "${HOME}/eb-flask"
cd "${HOME}/eb-flask" || exit 1
run 'python -m venv virt' python -m venv virt
printf '$ %s virt/bin/activate\n\n' "${verb}"
# shellcheck disable=SC1091
. "${HOME}/eb-flask/virt/bin/activate"
# the versions Flask brings with it are held, so that a new run gives the same list
export PIP_CONSTRAINT="${files}/constraints.txt"
run 'pip install flask==3.1.3' pip install flask==3.1.3
unset PIP_CONSTRAINT
run 'pip freeze > requirements.txt' freeze
run 'cat requirements.txt' cat requirements.txt

cp "${files}/application.py" "${files}/.ebignore" .
printf '$ python application.py &\n\n'
python application.py >"${HOME}/server.log" 2>&1 &
server=$!
curl -s -o /dev/null --retry 60 --retry-delay 1 --retry-connrefused http://127.0.0.1:5000/
run 'curl http://127.0.0.1:5000/' ask /
run 'curl http://127.0.0.1:5000/echo/bob' ask /echo/bob
kill "${server}"
deactivate
run 'cat .ebignore' cat .ebignore

# the tool, in an environment of its own
run 'python -m venv ../eb-cli' python -m venv ../eb-cli
run '../eb-cli/bin/pip install awsebcli==3.27.9' ../eb-cli/bin/pip install awsebcli==3.27.9
run '../eb-cli/bin/eb --version' ../eb-cli/bin/eb --version
