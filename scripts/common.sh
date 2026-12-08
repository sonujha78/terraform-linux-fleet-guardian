#!/usr/bin/env bash
# Shared helpers. Every docker query is filtered by this project's label,
# so other projects on this machine are never touched.
PROJECT_LABEL="project=terraform-linux-fleet-guardian"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WS="${FLEET_WS:-$(terraform -chdir="$ROOT/infra" workspace show 2>/dev/null || echo dev)}"
PREFIX="fleet-${WS}"
VAR_FILE="$ROOT/infra/envs/${WS}.tfvars"

fleet_containers() {
  docker ps -a --filter "label=${PROJECT_LABEL}" --filter "label=workspace=${WS}" --format '{{.Names}}' | sort
}

fleet_volumes() {
  docker volume ls -q --filter "label=${PROJECT_LABEL}" --filter "label=workspace=${WS}" | sort
}
