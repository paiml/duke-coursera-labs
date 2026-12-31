#!/bin/sh
# What learner types on the laptop: a key pair, the public half to the server, a login, a file.
set -u
cd "${HOME}" || exit 1
show() {
  printf '$ %s\n' "$1"
  printf '%s\n' "$1" | sh 2>&1
  printf '\n'
}
show 'install -d -m 700 ~/.ssh'
show 'ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519'
show '(cd ~/.ssh && stat -c "%A %n" *)'
# added to the end of the file, so settings that are already there stay. The first connection asks about the
# server's key; accept-new says yes once and remembers it.
show "printf 'Host server\n  User student\n  StrictHostKeyChecking accept-new\n' >>~/.ssh/config"
show 'cat ~/.ssh/config'
# ssh-copy-id adds the public half to the server's list of keys and replaces nothing there. The server asks for
# the account's password this once; in this demo a helper set up beforehand answers it.
show 'ssh-copy-id server'
show "printf '  PasswordAuthentication no\n' >>~/.ssh/config"
show 'ssh server "whoami; uname -n"'
show 'echo "hello from my laptop" > notes.txt'
show 'scp -q notes.txt server:'
show 'ssh server "ls; cat notes.txt"'
show 'chmod 644 ~/.ssh/id_ed25519'
show 'ssh server true'
show 'chmod 600 ~/.ssh/id_ed25519'
show 'ssh server "echo back in"'
