#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /data2 2>/dev/null || true
sed -i '/[[:space:]]\/data2[[:space:]]/d' /etc/fstab
wipefs -a -f "$D2" >/dev/null
partprobe "$D2" 2>/dev/null || true
rm -rf /data2 /home/student/df.txt /home/student/fsck.txt
systemctl daemon-reload
EOS
)"
info "Lab partition-ext4 cleaned up."
