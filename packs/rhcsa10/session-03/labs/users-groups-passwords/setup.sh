#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in alice bob dave; do id $u >/dev/null 2>&1 && userdel -r $u 2>/dev/null || true; done
for g in developers ops temp-team; do getent group $g >/dev/null && groupdel $g 2>/dev/null || true; done
groupadd temp-team
EOS
)"
info "Lab users-groups-passwords is ready. Log in with: ssh ${LAB_USER}@servera"
