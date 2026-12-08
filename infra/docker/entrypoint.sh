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

  rm -f /run/nginx.pid /run/crond.pid
  service cron start >/dev/null 2>&1 || true
  # if nginx cannot start, stay up and let the health check mark the node unhealthy
  nginx || echo "WARN: nginx failed to start" >&2
fi

exec /usr/sbin/sshd -D -e
