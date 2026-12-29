#!/bin/sh
# Runs on the "laptop". "key": go home, make a key pair and leave the public half for the server.
# "use": write the client's settings, connect, copy a file, close.
set -u
cd "${HOME}" || exit 1
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
if [ "$1" = key ]; then
  show 'cd'
  show 'install -d -m 700 ~/.ssh'
  show 'ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519'
  show '(cd ~/.ssh && stat -c "%A %n" *)'
  show 'cp ~/.ssh/id_ed25519.pub /handover/laptop.pub'
  exit 0
fi
# the first connection asks about the server's key; accept-new says yes once and remembers it
show "printf 'Host server\n  User student\n  StrictHostKeyChecking accept-new\n' >.ssh/config"
show 'cat .ssh/config'
show 'ssh server "whoami; uname -n"'
show 'ssh server "whoami; uname -n"'
show 'echo "hello from my laptop" > notes.txt'
show 'scp -q notes.txt server:'
show 'ssh server "ls; cat notes.txt"'
show 'chmod 644 .ssh/id_ed25519'
show 'ssh server true'
show 'chmod 600 .ssh/id_ed25519'
show 'ssh server "echo back in"'
