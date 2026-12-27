#!/bin/sh
# Ask the NVIDIA driver what is there, check that PyTorch reaches it, and watch it work. Needs a GPU.
# The queries name no process and no identifier of the card.
set -eu
cd "$(dirname "$0")" || exit 1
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
printf '$ python busy.py &\n'
.venv/bin/python busy.py &
busy=$!
printf '$ nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv -l 1\n'
timeout 9 nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv -l 1 || true
wait "${busy}"
