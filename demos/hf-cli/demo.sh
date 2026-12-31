#!/bin/sh
# The hf command as the lessons on the Hugging Face CLI and repositories use it. No account and no token.
# It needs the network: it reads one public model. The revision is named, so the files stay the same.
set -eu
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
cd "${work}" || exit 1
python3 -m venv .venv
rev=607a30d783dfa663caf39e06633721c8d4cfcd7e
path="${work}/.venv/bin:/usr/bin:/bin"

# show LINE: print the line and run exactly that line. env -i: no token of the machine is used, and hf prints for
# a person, not for a program.
show() {
  printf '$ %s\n' "$1"
  code=0
  out="$(printf '%s\n' "$1" | env -i PATH="${path}" HOME="${work}" HF_HOME="${work}/hf-home" NO_COLOR=1 \
    HF_HUB_DISABLE_PROGRESS_BARS=1 HF_HUB_DISABLE_TELEMETRY=1 HF_HUB_DISABLE_UPDATE_CHECK=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 sh 2>&1)" || code=$?
  if test -n "${out}"; then
    printf '%s\n' "${out}" | sed "s|${work}|.|g"
  fi
  printf '[exit %s]\n' "${code}"
}

# login_menu: the login asks how to log in, in a terminal; Ctrl+C leaves it there, so no code is asked for. The keys
# come through a named pipe and script runs in the foreground: a background job ignores Ctrl+C, and with the timeout of
# newer systems (uutils) the menu could then not be left.
login_menu() {
  printf '$ hf auth login\n'
  log="${work}/login.log" keys="${work}/keys"
  : >"${log}"
  mkfifo "${keys}"
  {
    n=0
    until grep -q 'Paste an access token' "${log}" || test "${n}" -gt 300; do
      n=$((n + 1))
      sleep 0.2
    done
    sleep 1
    printf '\003'
    sleep 5
  } >"${keys}" &
  typing=$!
  code=0
  timeout 120 script -qfec "stty cols 100 rows 30; exec env -i PATH=${path} HOME=${work} HF_HOME=${work}/hf-home NO_COLOR=1 TERM=xterm-256color HF_HUB_DISABLE_TELEMETRY=1 HF_HUB_DISABLE_UPDATE_CHECK=1 hf auth login" "${log}" <"${keys}" >/dev/null 2>&1 || code=$?
  wait "${typing}" || true
  sed 's/\x1b\[[0-9;?]*[A-Za-z]//g; s/\r//g' "${log}" | sed -n '/^? How would you like/,/^Aborted!/p' | sed '/^$/d'
  printf '[exit %s]\n' "${code}"
}

show 'pip install -q huggingface_hub==2.8.0'
show 'hf version'
show 'hf --help'
show 'hf auth whoami'
login_menu
show "hf download openai-community/gpt2 --revision ${rev} --dry-run | head -n 12"
show "hf download openai-community/gpt2 config.json --revision ${rev}"
show "hf download openai-community/gpt2 config.json --revision ${rev} --local-dir model"
show 'ls model'
show 'hf cache ls'
show 'hf cache prune --dry-run'
show 'hf cache rm model/openai-community/gpt2 --yes'
show 'hf cache ls'
show 'hf models info openai-community/gpt2 --expand pipeline_tag,library_name,gated'
