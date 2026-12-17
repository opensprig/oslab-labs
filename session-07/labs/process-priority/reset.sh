#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
pkill -x labburn-a 2>/dev/null || true; pkill -x labburn-b 2>/dev/null || true; pkill -x labburn-c 2>/dev/null || true
pkill -u student -x sleep 2>/dev/null || true
rm -f /home/student/top-cpu.pid /home/student/load.txt /usr/local/bin/labburn-a /usr/local/bin/labburn-b /usr/local/bin/labburn-c
EOS
)"
info "Lab process-priority cleaned up."
