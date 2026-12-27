#!/bin/sh
# Ask the NVIDIA driver what is there, check that PyTorch reaches it, and watch it work. Needs a GPU.
# The queries name no process and no identifier of the card.
set -eu
cd "$(dirname "$0")" || exit 1
if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo 'nvidia-smi is not here: this machine has no NVIDIA driver, so there is nothing to show' >&2
  exit 1
fi
query=name,memory.total,memory.used,utilization.gpu

show() {
  printf '$ %s\n' "$*"
  "$@"
  printf '\n'
}

show nvidia-smi --query-gpu=name,memory.total --format=csv
show nvidia-smi --query-gpu="${query}" --format=csv
python3 -m venv .venv
.venv/bin/pip install -q torch==2.14.1 numpy==2.2.6 >&2
show .venv/bin/python check_torch.py
printf '$ .venv/bin/python busy.py &\n'
.venv/bin/python busy.py &
busy=$!
printf '$ timeout 9 nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv -l 1\n'
timeout 9 nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv -l 1 || true
wait "${busy}"
