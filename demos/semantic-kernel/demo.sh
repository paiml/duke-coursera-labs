#!/bin/sh
# Semantic Kernel with an Azure OpenAI deployment name, run without an account.
set -eu
cd "$(dirname "$0")" || exit 1
image=semantic-kernel-demo:1.48.0
docker build -q --network host -t "${image}" . >/dev/null
# no network: try.py plays the model on this machine, and nothing else can be reached
docker run --rm --network none -e PYTHONWARNINGS=ignore "${image}" bash /work/inside.sh
