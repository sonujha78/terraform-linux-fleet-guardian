#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

mkdir -p "$ROOT/backups"
LOG="$ROOT/backups/drift-last.log"

terraform -chdir="$ROOT/infra" plan -detailed-exitcode -input=false -no-color -lock=false \
  -var-file="$VAR_FILE" > "$LOG" 2>&1
rc=$?

case "$rc" in
  0) echo "NO DRIFT: infrastructure matches the code (workspace ${WS})"
     logger -t fleet-drift "workspace ${WS}: no drift" ;;
  2) echo "DRIFT DETECTED in workspace ${WS}:"
     grep -E '^  # [a-z_]+\.[^ ]+ (will|must|has)|^Plan:' "$LOG" || true
     logger -t fleet-drift "workspace ${WS}: DRIFT detected" ;;
  *) echo "ERROR: terraform plan failed, see backups/drift-last.log"
     logger -t fleet-drift "workspace ${WS}: plan error" ;;
esac
exit "$rc"
