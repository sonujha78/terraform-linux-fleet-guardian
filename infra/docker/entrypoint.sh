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

printf '<h1>Fleet Guardian</h1>\n<p>hostname: %s</p>\n<p>role: %s</p>\n' \
  "$(hostname)" "${ROLE}" > /var/www/html/index.html

service cron start >/dev/null 2>&1 || true
nginx
exec /usr/sbin/sshd -D -e
