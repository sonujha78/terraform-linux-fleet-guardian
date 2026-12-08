#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

echo "== Fleet status: workspace '${WS}' =="
docker ps -a --filter "label=${PROJECT_LABEL}" --filter "label=workspace=${WS}" \
  --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'

running="$(docker ps -q --filter "label=${PROJECT_LABEL}" --filter "label=workspace=${WS}")"
if [ -n "$running" ]; then
  echo
  docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' $running
fi

echo
echo "Volumes:"
fleet_volumes | sed 's/^/  /'
echo "Networks:"
docker network ls --filter "label=${PROJECT_LABEL}" --filter "label=workspace=${WS}" --format '  {{.Name}}'
echo
echo "Terraform resources in state: $(terraform -chdir="$ROOT/infra" state list 2>/dev/null | wc -l)"
