#!/bin/sh
# The four cells that the film of this lesson shows, in order.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q pandas==2.3.3 matplotlib==3.10.7 scikit-learn==1.7.2 >&2
for cell in 1_load.py 2_guess.py 3_names.py 4_chart.py; do
  printf '$ python %s\n' "${cell}"
  .venv/bin/python "${cell}"
done
