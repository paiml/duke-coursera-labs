#!/bin/sh
# Runs on the "laptop": use the key, connect, copy a file, close.
set -u
cd "${HOME}" || exit 1
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
# the first connection asks about the server's key; accept-new says yes once and remembers it
printf 'Host server\n  User student\n  StrictHostKeyChecking accept-new\n' >.ssh/config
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
