#!/bin/sh
# SSH from one machine to another, both containers on your own computer: key, connect, copy, close.
set -eu
cd "$(dirname "$0")" || exit 1
net=ssh-demo
image=ssh-demo
trap 'docker rm -f ssh-demo-server ssh-demo-laptop >/dev/null 2>&1 || true; docker network rm "${net}" >/dev/null 2>&1 || true' EXIT

docker build -q -t "${image}" . >/dev/null 2>&1
docker network create "${net}" >/dev/null
docker run -d --name ssh-demo-server --hostname server --network "${net}" --network-alias server "${image}" >/dev/null
docker run -d --name ssh-demo-laptop --hostname laptop --network "${net}" -u student "${image}" sleep 600 >/dev/null

# 1. a key pair on the laptop: the private half stays here
printf '$ ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519\n\n'
docker exec ssh-demo-laptop sh -c 'install -d -m 700 ~/.ssh && ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519'
printf '$ %s\n' '(cd ~/.ssh && stat -c "%A %n" *)'
docker exec ssh-demo-laptop sh -c '(cd ~/.ssh && stat -c "%A %n" *)'
printf '\n'
# 2. the public half goes to the server: a cloud provider does this for you when you choose the key
docker exec ssh-demo-laptop cat /home/student/.ssh/id_ed25519.pub | docker exec -i -u student ssh-demo-server sh -c \
  'install -d -m 700 ~/.ssh && cat > ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'
# 3. connect, copy, close
docker exec -i ssh-demo-laptop sh -s <client.sh
