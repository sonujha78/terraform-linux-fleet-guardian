#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

archive="${1:-}"
if [ -z "$archive" ] || [ ! -f "$archive" ]; then
  echo "usage: $0 backups/<volume>-<YYYY-MM-DD-HHMM>.tar.gz" >&2
  exit 1
fi

file="$(basename "$archive")"
vol="$(sed -E 's/-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{4}\.tar\.gz$//' <<<"$file")"

# safety: only restore into a volume that belongs to this project
owner="$(docker volume inspect -f '{{index .Labels "project"}}' "$vol" 2>/dev/null || true)"
if [ "$owner" != "terraform-linux-fleet-guardian" ]; then
  echo "Refusing: volume '$vol' is not a project volume." >&2
  exit 1
fi

dir="$(cd "$(dirname "$archive")" && pwd)"
IMAGE="${PREFIX}-base:latest"

docker run --rm --entrypoint sh \
  -v "${vol}:/data" -v "${dir}:/backup:ro" "$IMAGE" \
  -c "find /data -mindepth 1 -delete && tar xzf /backup/${file} -C /data"

logger -t fleet-backup "restored ${file} into ${vol}"
echo "restored ${file} -> volume ${vol}"
