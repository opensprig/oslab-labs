#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
pkill -x labsleep 2>/dev/null || true
pkill -u student -x sleep 2>/dev/null || true
id tester >/dev/null 2>&1 && { pkill -u tester 2>/dev/null; userdel -r tester 2>/dev/null; } || true
rm -f /home/student/signals.txt /home/student/nohup.out /usr/local/bin/labsleep
EOS
)"
info "Lab job-control cleaned up."
