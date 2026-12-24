#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl set-default graphical.target
grubby --update-kernel=ALL --remove-args="lab=boot" 2>/dev/null || true
rm -f /home/student/blame.txt /home/student/boot-errors.txt
EOS
)"
info "Lab boot-target is ready. Log in with: ssh ${LAB_USER}@servera"
