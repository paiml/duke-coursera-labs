#!/bin/sh
# Azure OpenAI in Microsoft Foundry: what can be checked without an account.
set -eu
cd "$(dirname "$0")" || exit 1
image=python:3.12.16-bookworm
docker pull -q "${image}" >/dev/null
tar -cf - . | docker run --rm -i --network host "${image}" \
  bash -c "mkdir -p /work && tar -C /work -xf - && bash /work/inside.sh"
