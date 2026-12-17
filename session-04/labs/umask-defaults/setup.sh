#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
rm -rf /home/student/umaskdemo /home/student/umask.txt /etc/profile.d/lab-umask.sh
id dana >/dev/null 2>&1 && userdel -r dana 2>/dev/null || true
useradd -m dana; echo "dana:$PW" | chpasswd
EOS
)"
info "Lab umask-defaults is ready. Log in with: ssh ${LAB_USER}@servera"
