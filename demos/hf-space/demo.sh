#!/bin/sh
# The Space of the lesson, run on your own machine with the same library versions.
set -eu
cd "$(dirname "$0")" || exit 1
image=python:3.12.16-bookworm
docker pull -q "${image}" >/dev/null
# 4 CPUs: the runner that checks this demo has no more
out="$(mktemp)"
trap 'rm -f "${out}"' EXIT
code=0
tar -cf - . | docker run --rm -i --network host --cpus 4 -e OMP_NUM_THREADS=4 -e PYTHONWARNINGS=ignore -e HF_HUB_DISABLE_PROGRESS_BARS=1 \
  -e TRANSFORMERS_VERBOSITY=error -e HF_HUB_VERBOSITY=error -e GRADIO_ANALYTICS_ENABLED=False "${image}" \
  bash -c "mkdir -p /work && tar -C /work -xf - && bash /work/inside.sh" >"${out}" || code=$?
# the last line is margins.py's and goes to margins.sh, not to the screen
sed -n 's/^margin //p' "${out}" >margins.out
sed '/^margin /d' "${out}"
exit "${code}"
