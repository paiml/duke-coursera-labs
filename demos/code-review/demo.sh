#!/bin/sh
# A code review with open tools: Ruff and Bandit find two faults, then the fixed file passes.
set -eu
cd "$(dirname "$0")" || exit 1
image=python:3.14.11-trixie
docker pull -q "${image}" >/dev/null
tar -cf - . | docker run --rm -i "${image}" sh -c \
  'mkdir -p /w && cd /w && tar -xf - && pip install -q --root-user-action ignore --disable-pip-version-check -r requirements.txt >&2 && sh inside.sh'
