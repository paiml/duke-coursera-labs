#!/bin/sh
# A small language model in one file, on a normal CPU: download it, check it, start it as a server, ask it three things.
set -eu
cd "$(dirname "$0")" || exit 1
url=https://huggingface.co/mozilla-ai/Qwen2.5-0.5B-Instruct-llamafile/resolve/main/Qwen2.5-0.5B-Instruct-Q4_K_M.llamafile
api=http://127.0.0.1:8080/v1/chat/completions

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '\n'
}
ask() {
  printf "$ curl -sf %s -H 'Content-Type: application/json' -d @%s | jq -r '.choices[0].message.content'\n" "${api}" "$1"
  curl -sf "${api}" -H 'Content-Type: application/json' -d "@$1" | jq -r '.choices[0].message.content'
  printf '\n'
}

printf '$ curl -sSfL -o model.llamafile %s\n\n' "${url}"
curl -sSfL -o model.llamafile "${url}"
show sha256sum -c model.sha256
show chmod +x model.llamafile
show ./model.llamafile --version

printf '$ ./model.llamafile --server --nobrowser --host 127.0.0.1 --port 8080 --gpu disable\n\n'
./model.llamafile --server --nobrowser --host 127.0.0.1 --port 8080 --gpu disable >server.log 2>&1 &
server=$!
trap 'kill "${server}" 2>/dev/null || true; wait "${server}" 2>/dev/null || true' EXIT

n=0
while ! curl -s -f -o /dev/null http://127.0.0.1:8080/health; do
  n=$((n + 1))
  if [ "${n}" -ge 120 ]; then
    echo "the server did not come up" >&2
    tail -n 20 server.log >&2
    exit 1
  fi
  sleep 1
done

ask capital.json
ask merci.json
ask sum.json
