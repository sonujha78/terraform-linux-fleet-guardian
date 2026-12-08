#!/usr/bin/env bash
set -euo pipefail

ROLE="${NODE_ROLE:-app}"

if [ -n "${AUTHORIZED_KEY:-}" ]; then
  echo "${AUTHORIZED_KEY}" > /home/ops/.ssh/authorized_keys
  chmod 600 /home/ops/.ssh/authorized_keys
  chown ops:ops /home/ops/.ssh/authorized_keys
fi

ssh-keygen -A >/dev/null
mkdir -p /run/sshd

if [ "${ROLE}" != "bastion" ]; then
  mkdir -p /var/www/html/data
  printf '<h1>Fleet Guardian</h1>\n<p>hostname: %s</p>\n<p>role: %s</p>\n' \
    "$(hostname)" "${ROLE}" > /var/www/html/index.html
  [ -f /var/www/html/data/release.txt ] || \
    echo "release 1.0 created $(date -u +%FT%TZ) on $(hostname)" > /var/www/html/data/release.txt
  service cron start >/dev/null 2>&1 || true
  nginx
fi

exec /usr/sbin/sshd -D -e
