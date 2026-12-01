#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /lvdata 2>/dev/null || true
[ -f /var/lib/lab-fstab.orig ] && cp /var/lib/lab-fstab.orig /etc/fstab
lvremove -f vglab 2>/dev/null || true
vgremove -f vglab 2>/dev/null || true
pvremove -f "$D1" "$D2" 2>/dev/null || true
wipefs -a -f "$D1" "$D2" >/dev/null
rm -rf /lvdata
systemctl daemon-reload
EOS
)"
info "Lab lvm-storage cleaned up."
