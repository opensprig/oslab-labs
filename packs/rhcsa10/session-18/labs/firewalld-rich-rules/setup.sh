#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install firewalld >/dev/null
systemctl enable --now firewalld >/dev/null 2>&1
firewall-cmd --permanent --delete-zone=labzone >/dev/null 2>&1 || true
for p in 8443/tcp 7777/tcp 9090/tcp; do firewall-cmd --permanent --remove-port=$p >/dev/null 2>&1 || true; done
firewall-cmd --permanent --remove-service=https >/dev/null 2>&1 || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.0.2.0/24" service name="http" reject' >/dev/null 2>&1 || true
firewall-cmd --reload >/dev/null
rm -f /home/student/labzone.txt /home/student/fw-list.txt
EOS
)"
info "Lab firewalld-rich-rules is ready. Log in with: ssh ${LAB_USER}@servera"
