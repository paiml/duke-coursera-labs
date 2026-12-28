#!/bin/sh
# The app of the Space on a normal CPU: install, start, ask the page and ask the API. No account.
set -eu
cd "$(dirname "$0")" || exit 1
docker run --rm -v "$(pwd):/src:ro" python:3.12.12-slim-trixie sh -c '
  cp -r /src /work && cd /work
  export HF_HUB_DISABLE_PROGRESS_BARS=1 GRADIO_ANALYTICS_ENABLED=False
  pip install -q torch==2.13.0 --index-url https://download.pytorch.org/whl/cpu 2>/dev/null
  pip install -q -r requirements.txt gradio==6.34.0 gradio_client==2.7.2 spaces==0.53.0 2>/dev/null
  python app.py >app.log 2>&1 &
  n=0
  until python -c "import urllib.request as u; u.urlopen(\"http://127.0.0.1:7860\")" 2>/dev/null; do
    n=$((n + 1)); [ "$n" -lt 120 ] || { cat app.log >&2; exit 1; }
    sleep 1
  done
  printf "\$ python app.py &\n\n\$ python call.py http://127.0.0.1:7860\n"
  python call.py http://127.0.0.1:7860
'
