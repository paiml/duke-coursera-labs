#!/bin/sh
# SSH from one machine to another, both containers on your own computer: key, copy the key, connect, copy a file.
set -eu
cd "$(dirname "$0")" || exit 1
net=ssh-demo
image=ssh-demo
trap 'docker rm -f ssh-demo-server ssh-demo-laptop >/dev/null 2>&1 || true; docker network rm "${net}" >/dev/null 2>&1 || true' EXIT

docker build -q -t "${image}" . >/dev/null 2>&1
docker network create "${net}" >/dev/null
docker run -d --name ssh-demo-server --hostname server --network "${net}" --network-alias server "${image}" >/dev/null
docker run -d --name ssh-demo-laptop --hostname laptop --network "${net}" "${image}" sleep 600 >/dev/null

# everything is typed on the laptop, by an ordinary user
printf '$ su - learner\n\n'
docker exec -i ssh-demo-laptop su - learner -c 'sh -s' <client.sh
