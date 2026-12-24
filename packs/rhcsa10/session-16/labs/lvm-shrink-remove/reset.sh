#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /lvtmp 2>/dev/null || true
sed -i '/\/lvtmp/d' /etc/fstab
lvremove -f vgtmp 2>/dev/null || true
vgremove -f vgtmp 2>/dev/null || true
pvremove -f "$D2" 2>/dev/null || true
wipefs -a -f "$D2" >/dev/null
rm -rf /lvtmp /home/student/lvs.txt
systemctl daemon-reload
EOS
)"
info "Lab lvm-shrink-remove cleaned up."
