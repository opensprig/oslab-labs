#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera serverb
on_sudo serverb "$V$(cat <<'EOS'
rm -f /etc/exports.d/labhomes.exports
exportfs -rav >/dev/null 2>&1 || true
EOS
)"
on_sudo servera "$V$(cat <<'EOS'
systemctl disable --now autofs 2>/dev/null || true
umount /remote/user1 /remote/user2 2>/dev/null || true
rm -rf /etc/auto.master.d/homes.autofs /etc/auto.homes /remote /home/student/user1.txt /home/student/user2.txt
EOS
)"
info "Lab autofs-wildcard cleaned up."
