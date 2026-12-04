#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"
# Partition names: /dev/sdb1, or /dev/nvme0n2p1 for an NVMe disk.
V="${V}P1=$(printf %q "$(lab_part "$LAB_DISK1" 1)");P2=$(printf %q "$(lab_part "$LAB_DISK1" 2)");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /data 2>/dev/null || true
swapoff $P2 2>/dev/null || true
[ -f /var/lib/lab-fstab.orig ] && cp /var/lib/lab-fstab.orig /etc/fstab
wipefs -a -f "$D1" >/dev/null
partprobe "$D1" 2>/dev/null || true
rm -rf /data
systemctl daemon-reload
EOS
)"
info "Lab basic-storage cleaned up."
