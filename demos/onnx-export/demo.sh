#!/bin/sh
# Export a small classifier to ONNX with Optimum and check that it answers the same.
set -eu
cd "$(dirname "$0")" || exit 1
image=python:3.12.16-bookworm
docker pull -q "${image}" >/dev/null
# 4 CPUs: the runner that checks this demo has no more
tar -cf - . | docker run --rm -i --network host --cpus 4 -e PYTHONWARNINGS=ignore \
  -e HF_HUB_DISABLE_PROGRESS_BARS=1 "${image}" \
  bash -c "mkdir -p /work && tar -C /work -xf - && bash /work/inside.sh"
