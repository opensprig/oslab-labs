#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
[ -f /var/lib/lab-grub.orig ] && cp /var/lib/lab-grub.orig /etc/default/grub || cp /etc/default/grub /var/lib/lab-grub.orig
rm -f /home/student/default-target.txt /home/student/targets.txt /home/student/deps.txt /home/student/grubby.txt
EOS
)"
info "Lab boot-targets-grub is ready. Log in with: ssh ${LAB_USER}@servera"
