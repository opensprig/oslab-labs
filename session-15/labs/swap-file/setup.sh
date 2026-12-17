#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
swapoff /swapfile 2>/dev/null || true
sed -i '/^\/swapfile[[:space:]]/d' /etc/fstab
rm -f /swapfile /home/student/swap.txt
systemctl daemon-reload
EOS
)"
info "Lab swap-file is ready. Log in with: ssh ${LAB_USER}@servera"
