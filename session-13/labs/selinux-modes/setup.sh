#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
setenforce 1
sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
rm -f /home/student/sestatus.txt /home/student/mode-permissive.txt /home/student/user-label.txt /home/student/sshd-label.txt
EOS
)"
info "Lab selinux-modes is ready. Log in with: ssh ${LAB_USER}@servera"
