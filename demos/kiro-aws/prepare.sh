#!/bin/sh
# What a recording needs beside the image: the AWS command line and moto, the local stand-in, on port 15056.
set -eu
zip="$(mktemp -d)"
trap 'rm -rf "${zip:?}"' EXIT
curl -sSf -o "${zip}/aws.zip" https://awscli.amazonaws.com/awscli-exe-linux-x86_64-2.38.5.zip
printf '%s  %s\n' 5def7d1b7e55d892f9a381bb2cb2081a685712464be0d36d5d706af0ac48d0d3 "${zip}/aws.zip" | sha256sum -c -
unzip -q "${zip}/aws.zip" -d "${zip}"
"${zip}/aws/install" -i "${HOME}/aws-cli" -b "${HOME}/.local/bin" >/dev/null
pip install -q --user 'moto[server]==5.2.7'
setsid -f "${HOME}/.local/bin/moto_server" -H 127.0.0.1 -p 15056 >"${HOME}/moto.log" 2>&1
n=0
until curl -s -o /dev/null http://127.0.0.1:15056/; do
  n=$((n + 1))
  if [ "${n}" -ge 60 ]; then
    cat "${HOME}/moto.log" >&2
    exit 1
  fi
  sleep 1
done
