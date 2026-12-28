#!/bin/sh
# Runs in the container: pinned packages, then the lesson's writes and reads.
set -eu
pip install -q --disable-pip-version-check --root-user-action=ignore deltalake==1.7.0 pyarrow==27.0.0
python -c 'import deltalake; print("deltalake", deltalake.__version__)'
python demo.py
