#!/bin/sh
# A vision model at the edge: build once, then classify a picture with the network switched off.
set -eu
cd "$(dirname "$0")" || exit 1

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}

printf '$ docker build -q -t edge-vision .\n\n'
docker build -q -t edge-vision . >/dev/null 2>&1
printf '$ docker run --rm --network none edge-vision sh -c '\''stat -c "%%s %%n" /models/*.onnx'\''\n'
docker run --rm --network none edge-vision sh -c 'stat -c "%s %n" /models/*.onnx'
printf '\n'
show docker run --rm --network none edge-vision python classify.py /models/mobilenetv2-12.onnx macaw.jpg
show docker run --rm --network none edge-vision python classify.py /models/mobilenetv2-12-int8.onnx macaw.jpg
