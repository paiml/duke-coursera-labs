#!/bin/sh
# The hf command as the lessons on the Hugging Face CLI and repositories use it. No account and no token.
# It needs the network: it reads one public model. The revision is named, so the files stay the same.
set -eu
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
cd "${work}" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q huggingface_hub==2.8.0 >&2
rev=607a30d783dfa663caf39e06633721c8d4cfcd7e

# env -i: no token of the machine is used, and hf prints for a person, not for a program
show() {
  printf '$ %s\n' "$*"
  code=0
  out="$(env -i PATH="${work}/.venv/bin:/usr/bin:/bin" HOME="${work}" HF_HOME="${work}/hf-home" NO_COLOR=1 \
    HF_HUB_DISABLE_PROGRESS_BARS=1 HF_HUB_DISABLE_TELEMETRY=1 HF_HUB_DISABLE_UPDATE_CHECK=1 "$@" 2>&1)" || code=$?
  printf '%s\n' "${out}" | sed "s|${work}|.|g"
  printf '[exit %s]\n' "${code}"
}

show hf version
show hf auth whoami
show hf download openai-community/gpt2 --revision "${rev}" --dry-run
show hf download openai-community/gpt2 config.json --revision "${rev}"
show hf download openai-community/gpt2 config.json --revision "${rev}" --local-dir model
show ls model
show hf cache ls
show hf cache rm model/openai-community/gpt2 --yes
show hf cache ls
show hf models info openai-community/gpt2 --expand pipeline_tag,library_name,gated
