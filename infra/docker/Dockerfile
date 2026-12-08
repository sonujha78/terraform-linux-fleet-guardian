FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openssh-server nginx curl jq procps iproute2 cron ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash ops \
 && usermod -p '*' ops \
 && mkdir -p /run/sshd /home/ops/.ssh \
 && chmod 700 /home/ops/.ssh \
 && chown ops:ops /home/ops/.ssh

COPY sshd_config /etc/ssh/sshd_config
COPY nginx-default.conf /etc/nginx/sites-available/default
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 22 80
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
