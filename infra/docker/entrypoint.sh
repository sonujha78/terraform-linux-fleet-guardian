#!/usr/bin/env bash
set -euo pipefail

ROLE="${NODE_ROLE:-app}"

if [ -n "${AUTHORIZED_KEY:-}" ]; then
  # Recreate the file on every start: works on first boot and on restarts,
  # and needs no CAP_FOWNER (umask 077 gives mode 600 without chmod).
  rm -f /home/ops/.ssh/authorized_keys
  ( umask 077; printf '%s\n' "${AUTHORIZED_KEY}" > /home/ops/.ssh/authorized_keys )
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
  nginx || echo "WARN: nginx failed to start" >&2
fi

exec /usr/sbin/sshd -D -e
