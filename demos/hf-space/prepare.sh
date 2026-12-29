#!/bin/sh
# What a recording needs beside the image: the versions the demo pins.
set -eu
pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check \
  --extra-index-url https://download.pytorch.org/whl/cpu \
  "torch==2.13.0+cpu" transformers==5.27.1 gradio==6.34.0 spaces==0.53.0
