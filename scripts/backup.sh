#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

BACKUP_DIR="$ROOT/backups"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
STAMP="$(date +%F-%H%M)"
IMAGE="${PREFIX}-base:latest"
mkdir -p "$BACKUP_DIR"

# only the app data volumes (monitoring data is disposable)
vols="$(fleet_volumes | grep -E -- '-app-[0-9]+-data$' || true)"
if [ -z "$vols" ]; then
  echo "No app volumes found for workspace '${WS}'." >&2
  exit 1
fi

for vol in $vols; do
  archive="${vol}-${STAMP}.tar.gz"
  docker run --rm --user "$(id -u):$(id -g)" --entrypoint tar \
    -v "${vol}:/data:ro" -v "${BACKUP_DIR}:/backup" "$IMAGE" \
    czf "/backup/${archive}" -C /data .
  echo "backed up ${vol} -> backups/${archive}"
done

( cd "$BACKUP_DIR" && sha256sum ./fleet-"${WS}"-app-*-"${STAMP}".tar.gz > "${WS}-${STAMP}.sha256" )

find "$BACKUP_DIR" -type f \( -name '*.tar.gz' -o -name '*.sha256' \) -mtime +"$RETENTION_DAYS" -delete

logger -t fleet-backup "backup ${STAMP} complete for workspace ${WS}"
echo "checksums: backups/${WS}-${STAMP}.sha256"
