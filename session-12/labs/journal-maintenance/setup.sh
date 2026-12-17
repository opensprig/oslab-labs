#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
gpasswd -d student systemd-journal 2>/dev/null || true
rm -f /home/student/disk-usage.txt /home/student/boots.txt /home/student/vacuum.txt
EOS
)"
info "Lab journal-maintenance is ready. Log in with: ssh ${LAB_USER}@servera"
