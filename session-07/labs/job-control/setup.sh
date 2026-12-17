#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
pkill -x labsleep 2>/dev/null || true
pkill -u student -x sleep 2>/dev/null || true
id tester >/dev/null 2>&1 && { pkill -u tester 2>/dev/null; userdel -r tester 2>/dev/null; } || true
rm -f /home/student/signals.txt /home/student/nohup.out
cp /usr/bin/sleep /usr/local/bin/labsleep
useradd -m tester
setsid sudo -u student -H bash -c 'nohup /usr/local/bin/labsleep 3004 >/dev/null 2>&1 &' </dev/null >/dev/null 2>&1
for n in 3101 3102 3103; do setsid sudo -u tester -H bash -c "nohup /usr/local/bin/labsleep $n >/dev/null 2>&1 &" </dev/null >/dev/null 2>&1; done
sleep 1
EOS
)"
info "Lab job-control is ready. Log in with: ssh ${LAB_USER}@servera"
