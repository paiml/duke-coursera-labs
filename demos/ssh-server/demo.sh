#!/bin/sh
# SSH from one machine to another, both containers on your own computer: key, connect, copy, close.
set -eu
cd "$(dirname "$0")" || exit 1
net=ssh-demo
image=ssh-demo
# handover: a folder both machines see, to carry the public key across
trap 'docker rm -f ssh-demo-server ssh-demo-laptop >/dev/null 2>&1 || true; docker network rm "${net}" >/dev/null 2>&1 || true; docker volume rm ssh-demo-handover >/dev/null 2>&1 || true' EXIT

docker build -q -t "${image}" . >/dev/null 2>&1
docker network create "${net}" >/dev/null
docker run -d --name ssh-demo-server --hostname server --network "${net}" --network-alias server -v ssh-demo-handover:/handover "${image}" >/dev/null
docker run -d --name ssh-demo-laptop --hostname laptop --network "${net}" -u student -v ssh-demo-handover:/handover "${image}" sleep 600 >/dev/null

# 1. a key pair on the laptop: the private half stays here
printf '$ ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519\n\n'
docker exec ssh-demo-laptop sh -c 'install -d -m 700 ~/.ssh && ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519'
printf '$ %s\n' '(cd ~/.ssh && stat -c "%A %n" *)'
docker exec ssh-demo-laptop sh -c '(cd ~/.ssh && stat -c "%A %n" *)'
printf '\n'
# 2. the public half goes to the server. A cloud provider does this step for you when you choose the key.
printf '$ cp ~/.ssh/id_ed25519.pub /handover/laptop.pub\n\n'
docker exec ssh-demo-laptop sh -c 'cp ~/.ssh/id_ed25519.pub /handover/laptop.pub'
# typed on the server, in its own terminal: a new account has no key list yet, so a copy is the whole step
printf '# typed on the server, in its own terminal\n'
printf '$ install -d -m 700 .ssh\n\n'
docker exec -u student -w /home/student ssh-demo-server sh -c 'install -d -m 700 .ssh'
printf '$ cp /handover/laptop.pub .ssh/authorized_keys\n\n'
docker exec -u student -w /home/student ssh-demo-server sh -c 'cp /handover/laptop.pub .ssh/authorized_keys'
printf '# back on the laptop\n'
# 3. connect, copy, close
docker exec -i ssh-demo-laptop sh -s <client.sh
