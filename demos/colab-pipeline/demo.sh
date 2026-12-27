#!/bin/sh
# The notebook of the Colab lessons, as far as it runs without a GPU. In Colab torch and transformers are already there
# and the notebook takes a GPU; here they are installed for the CPU, with the versions named below.
set -eu
cd "$(dirname "$0")" || exit 1

# the notebook and the script must say the same: every cell but the shell cell, against the script without its first line
# (the jq program is a file of its own: bashrs takes a quoted word of it for a shell builtin, paiml/bashrs#1491)
jq -r -f cells.jq pipeline_demo.ipynb >cells.py
sed '1d' pipeline_demo.py >script.py
diff cells.py script.py

python3 -m venv .venv
.venv/bin/pip install -q torch==2.14.1 --index-url https://download.pytorch.org/whl/cpu >&2
.venv/bin/pip install -q transformers==5.20.2 >&2
printf '$ python pipeline_demo.py\n'
.venv/bin/python pipeline_demo.py >out.txt
cat out.txt
