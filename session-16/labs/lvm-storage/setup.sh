#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
lsblk "$D1" "$D2" >/dev/null 2>&1 || { echo "Disks $D1 and $D2 not found. Add two 1 GB disks to servera or set LAB_DISK1 and LAB_DISK2." >&2; exit 1; }
[ -f /var/lib/lab-fstab.orig ] && cp /var/lib/lab-fstab.orig /etc/fstab || cp /etc/fstab /var/lib/lab-fstab.orig
umount /lvdata 2>/dev/null || true
lvremove -f vglab 2>/dev/null || true
vgremove -f vglab 2>/dev/null || true
pvremove -f "$D1" "$D2" 2>/dev/null || true
wipefs -a -f "$D1" "$D2" >/dev/null
rm -rf /lvdata
systemctl daemon-reload
EOS
)"
info "Lab lvm-storage is ready. Log in with: ssh ${LAB_USER}@servera"
