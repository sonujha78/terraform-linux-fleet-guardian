#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

fail=0
pass() { printf 'PASS  %s\n' "$1"; }
bad()  { printf 'FAIL  %s\n' "$1"; fail=1; }

echo "== Hardening audit: workspace '${WS}' =="
for c in $(fleet_containers); do
  info=$(docker inspect "$c")

  # SSH rules apply only to the nodes that run sshd (not to monitoring containers)
  case "$c" in
    *-bastion|*-app-*|*-lb)
      sshd_out=$(docker exec "$c" sshd -T 2>/dev/null || true)
      grep -qi '^permitrootlogin no'        <<<"$sshd_out" && pass "$c ssh root login disabled"     || bad "$c ssh root login enabled"
      grep -qi '^passwordauthentication no' <<<"$sshd_out" && pass "$c ssh password login disabled" || bad "$c ssh password login enabled"
      ;;
  esac

  jq -e '.[0].HostConfig.SecurityOpt | index("no-new-privileges:true")' <<<"$info" >/dev/null \
    && pass "$c no-new-privileges set" || bad "$c no-new-privileges missing"
  jq -e '.[0].HostConfig.CapDrop | index("ALL")' <<<"$info" >/dev/null \
    && pass "$c all capabilities dropped" || bad "$c capabilities not dropped"
  jq -e '.[0].HostConfig.Memory > 0' <<<"$info" >/dev/null \
    && pass "$c memory limit set" || bad "$c no memory limit"
  jq -e '.[0].HostConfig.Privileged == false' <<<"$info" >/dev/null \
    && pass "$c not privileged" || bad "$c is privileged"

  health=$(jq -r '.[0].State.Health.Status // "none"' <<<"$info")
  [ "$health" = "healthy" ] && pass "$c health: healthy" || bad "$c health: $health"
done

echo
[ "$fail" -eq 0 ] && echo "RESULT: ALL CHECKS PASSED" || echo "RESULT: SOME CHECKS FAILED"
exit "$fail"
