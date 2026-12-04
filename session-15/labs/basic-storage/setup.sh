#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"
# Partition names: /dev/sdb1, or /dev/nvme0n2p1 for an NVMe disk.
V="${V}P1=$(printf %q "$(lab_part "$LAB_DISK1" 1)");P2=$(printf %q "$(lab_part "$LAB_DISK1" 2)");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
lsblk "$D1" >/dev/null 2>&1 || { echo "Disk $D1 not found. Add a 1 GB disk to servera or set LAB_DISK1." >&2; exit 1; }
[ -f /var/lib/lab-fstab.orig ] && cp /var/lib/lab-fstab.orig /etc/fstab || cp /etc/fstab /var/lib/lab-fstab.orig
umount /data 2>/dev/null || true
swapoff $P2 2>/dev/null || true
wipefs -a -f "$D1" >/dev/null
partprobe "$D1" 2>/dev/null || true
rm -rf /data
systemctl daemon-reload
EOS
)"
info "Lab basic-storage is ready. Log in with: ssh ${LAB_USER}@servera"
