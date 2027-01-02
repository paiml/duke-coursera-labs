#!/bin/sh
# What the film of this lesson shows: the request that a search app receives. Nothing is sent.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q google-cloud-discoveryengine==0.20.9 >&2
printf '$ python search.py\n'
.venv/bin/python search.py
