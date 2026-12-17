#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in anna omar kate; do id $u >/dev/null 2>&1 && userdel -r $u 2>/dev/null || true; getent group $u >/dev/null && groupdel $u 2>/dev/null || true; done
for g in sales support helpdesk oldteam; do getent group $g >/dev/null && groupdel $g || true; done
rm -rf /srv/sales
for u in anna omar kate; do useradd -m $u; echo "$u:$PW" | chpasswd; done
groupadd oldteam
EOS
)"
info "Lab shared-groups is ready. Log in with: ssh ${LAB_USER}@servera"
