#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
sed -i '/labweb/d' /etc/hosts
hostnamectl set-hostname "" --pretty 2>/dev/null || true
rm -f /home/student/nss.txt /home/student/resolv.txt /home/student/servera-ip.txt
EOS
)"
info "Lab hostname-resolution is ready. Log in with: ssh ${LAB_USER}@servera"
