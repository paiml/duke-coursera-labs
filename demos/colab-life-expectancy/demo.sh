#!/bin/sh
# The four cells that the film of this lesson shows, in order. It needs the network: it reads one file at one commit.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q pandas==2.3.3 matplotlib==3.10.7 >&2
for cell in 1_wrong_address.py 2_load.py 3_wrong_column.py 4_chart.py; do
  printf '$ python %s\n' "${cell}"
  .venv/bin/python "${cell}"
done
