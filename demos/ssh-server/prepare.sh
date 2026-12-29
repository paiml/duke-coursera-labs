#!/bin/sh
# Setup that a film does not show, for a recording in one bare Debian container. The container is the laptop and,
# through sshd on its loopback address, also the server "server" with the account student.
set -eu
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y --no-install-recommends openssh-server openssh-client >/dev/null 2>&1
useradd -m -s /bin/bash student
usermod -p '*' student
install -d -m 1777 /handover
mkdir -p /run/sshd
printf 'PasswordAuthentication no\n' >/etc/ssh/sshd_config.d/keys-only.conf
/usr/sbin/sshd
printf '127.0.0.1 server\n' >>/etc/hosts
