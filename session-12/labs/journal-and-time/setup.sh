#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
rm -rf /var/log/journal
rm -f /etc/systemd/journald.conf.d/lab.conf
timedatectl set-timezone UTC
timedatectl set-ntp false 2>/dev/null || true
sed -i "/^server 172.25.250.9/d" /etc/chrony.conf
systemctl restart systemd-journald
EOS
)"
info "Lab journal-and-time is ready. Log in with: ssh ${LAB_USER}@servera"
