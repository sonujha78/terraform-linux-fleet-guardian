#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

app_restarted=0
for c in $(fleet_containers); do
  state=$(docker inspect -f '{{.State.Status}}' "$c")
  health=$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$c")

  if [ "$state" != "running" ]; then
    action="start"
  elif [ "$health" = "unhealthy" ]; then
    action="restart"
  else
    echo "OK    $c ($state/$health)"
    continue
  fi

  echo "HEAL  $c ($state/$health) -> docker $action"
  logger -t fleet-health "$c state=$state health=$health action=$action"
  docker "$action" "$c" >/dev/null
  case "$c" in *-app-*) app_restarted=1 ;; esac
done

# the load balancer resolves upstream IPs at start, so refresh it after an app node changed
if [ "$app_restarted" -eq 1 ]; then
  sleep 3
  docker exec "${PREFIX}-lb" nginx -s reload >/dev/null 2>&1 \
    && echo "RELOAD ${PREFIX}-lb (upstreams refreshed)" || echo "WARN  could not reload ${PREFIX}-lb"
fi
