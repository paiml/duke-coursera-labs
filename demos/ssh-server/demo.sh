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
docker exec -i ssh-demo-laptop sh -s key <client.sh
# 2. the public half goes to the server. A cloud provider does this step for you when you choose the key.
# The line is added to the list of keys, never copied over it: a server may already hold keys that must stay.
# The lint reads any such line as a planted back door; here it is the step the lesson teaches.
# bashrs disable-next-line=SEC022
add='cat /handover/laptop.pub >>.ssh/authorized_keys'
printf '# typed on the server, in its own terminal\n'
printf '$ su - student\n\n'
printf '$ install -d -m 700 .ssh\n\n'
printf '$ %s\n\n' "${add}"
printf '%s\n' 'install -d -m 700 .ssh' "${add}" | docker exec -i ssh-demo-server su - student
printf '# back on the laptop\n'
# 3. connect, copy, close
docker exec -i ssh-demo-laptop sh -s use <client.sh
