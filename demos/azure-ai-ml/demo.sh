#!/bin/sh
# Azure Machine Learning with azure-ai-ml: connect, read the data file and count it. No account is needed.
set -eu
cd "$(dirname "$0")" || exit 1
image=python:3.12.16-bookworm
docker pull -q "${image}" >/dev/null
tar -cf - . | docker run --rm -i --network host -e PYTHONWARNINGS=ignore -e PIP_ROOT_USER_ACTION=ignore \
  -e PIP_DISABLE_PIP_VERSION_CHECK=1 "${image}" bash -c "mkdir -p /work && tar -C /work -xf - && bash /work/inside.sh"
