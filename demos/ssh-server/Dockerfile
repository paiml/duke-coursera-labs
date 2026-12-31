FROM debian:13.3-slim
# One image for both machines. student is the account on the server, learner the person at the laptop. The
# password is a throwaway for a container that publishes no port; ssh-copy-id needs it once.
RUN apt-get update && apt-get install -y --no-install-recommends openssh-server openssh-client \
    && rm -rf /var/lib/apt/lists/* && mkdir -p /run/sshd \
    && useradd -m -s /bin/bash student && echo 'student:demo-only' | chpasswd \
    && useradd -m -s /bin/bash learner \
    && printf '#!/bin/sh\necho demo-only\n' >/usr/local/bin/demo-askpass && chmod 755 /usr/local/bin/demo-askpass \
    && printf 'export SSH_ASKPASS=/usr/local/bin/demo-askpass SSH_ASKPASS_REQUIRE=force\n' >>/home/learner/.profile
CMD ["/usr/sbin/sshd", "-D", "-e"]
