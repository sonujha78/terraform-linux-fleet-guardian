#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

heal() {
  echo "HEAL  $1 ($2) -> docker $3"
  logger -t fleet-health "$1 state=$2 action=$3"
  docker "$3" "$1" >/dev/null
}

for c in $(fleet_containers); do
  state=$(docker inspect -f '{{.State.Status}}' "$c")
  health=$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$c")

  case "$state/$health" in
    running/healthy|running/none) echo "OK    $c ($state/$health)" ;;
    running/starting)             echo "WAIT  $c is still starting" ;;
    running/unhealthy)            heal "$c" "$state/$health" restart ;;
    restarting/*)                 echo "WAIT  $c is restarting (see: docker logs $c)" ;;
    *)                            heal "$c" "$state/$health" start ;;
  esac
done
