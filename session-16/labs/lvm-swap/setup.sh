#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
lsblk "$D2" >/dev/null 2>&1 || { echo "Disk $D2 not found. Add a second 1 GB disk or set LAB_DISK2." >&2; exit 1; }
swapoff /dev/vgswap/lvswap 2>/dev/null || true
sed -i '/vgswap/d' /etc/fstab
lvremove -f vgswap 2>/dev/null || true
vgremove -f vgswap 2>/dev/null || true
pvremove -f "$D2" 2>/dev/null || true
wipefs -a -f "$D2" >/dev/null
rm -f /home/student/swap-lv.txt
systemctl daemon-reload
EOS
)"
info "Lab lvm-swap is ready. Log in with: ssh ${LAB_USER}@servera"
