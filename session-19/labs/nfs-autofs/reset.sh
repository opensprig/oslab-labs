#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera serverb
on_sudo serverb "$V$(cat <<'EOS'
rm -f /etc/exports.d/lab.exports
exportfs -rav >/dev/null 2>&1 || true
rm -rf /export/data
EOS
)"
on_sudo servera "$V$(cat <<'EOS'
umount /mnt/nfs-test 2>/dev/null || true
systemctl disable --now autofs 2>/dev/null || true
rm -rf /etc/auto.master.d/lab.autofs /etc/auto.lab /mnt/nfs-test /home/student/exports.txt
EOS
)"
info "Lab nfs-autofs cleaned up."
