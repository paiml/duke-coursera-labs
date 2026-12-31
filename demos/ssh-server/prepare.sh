#!/bin/sh
# Setup that a film does not show, for a recording in one bare Debian container. The container is the laptop, with
# the user learner, and through sshd on its loopback address also the server "server" with the account student.
set -eu
apt-get update -qq >/dev/null 2>&1
apt-get install -qq -y --no-install-recommends openssh-server openssh-client >/dev/null 2>&1
useradd -m -s /bin/bash student
echo 'student:demo-only' | chpasswd
useradd -m -s /bin/bash learner
printf '#!/bin/sh\necho demo-only\n' >/usr/local/bin/demo-askpass
chmod 755 /usr/local/bin/demo-askpass
printf 'export SSH_ASKPASS=/usr/local/bin/demo-askpass SSH_ASKPASS_REQUIRE=force\n' >>/home/learner/.profile
mkdir -p /run/sshd
# it listens on the loopback address only: the passwords are known
/usr/sbin/sshd -o ListenAddress=127.0.0.1
printf '127.0.0.1 server\n' >>/etc/hosts
