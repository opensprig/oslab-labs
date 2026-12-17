#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
[ -f /var/lib/lab-chrony.conf.orig ] && cp /var/lib/lab-chrony.conf.orig /etc/chrony.conf && rm -f /var/lib/lab-chrony.conf.orig
systemctl restart chronyd 2>/dev/null || true
rm -f /home/student/timedate.txt /home/student/tracking.txt /home/student/sources.txt
EOS
)"
info "Lab chrony-time cleaned up."
