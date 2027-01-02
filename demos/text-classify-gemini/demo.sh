#!/bin/sh
# The two commands that the film of this lesson shows. No key: the model is not asked here.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q pydantic==2.14.4 google-genai==2.33.0 >&2
.venv/bin/python -c 'import classify'
for script in labels.py evaluate.py; do
  printf '$ python %s\n' "${script}"
  .venv/bin/python "${script}"
done
