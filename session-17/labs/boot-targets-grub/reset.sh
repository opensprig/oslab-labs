#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
[ -f /var/lib/lab-grub.orig ] && cp /var/lib/lab-grub.orig /etc/default/grub && rm -f /var/lib/lab-grub.orig
grub2-mkconfig -o /boot/grub2/grub.cfg >/dev/null 2>&1 || true
rm -f /home/student/default-target.txt /home/student/targets.txt /home/student/deps.txt /home/student/grubby.txt
EOS
)"
info "Lab boot-targets-grub cleaned up."
