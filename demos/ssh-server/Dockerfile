FROM debian:13.3-slim
RUN apt-get update && apt-get install -y --no-install-recommends openssh-server openssh-client \
    && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student && usermod -p '*' student \
    && install -d -m 1777 /handover && mkdir -p /run/sshd && printf 'PasswordAuthentication no\n' > /etc/ssh/sshd_config.d/keys-only.conf
CMD ["/usr/sbin/sshd", "-D", "-e"]
