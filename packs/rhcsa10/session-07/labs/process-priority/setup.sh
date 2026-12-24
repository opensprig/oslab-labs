#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
pkill -x labburn-a 2>/dev/null || true; pkill -x labburn-b 2>/dev/null || true; pkill -x labburn-c 2>/dev/null || true
pkill -u student -x sleep 2>/dev/null || true
rm -f /home/student/top-cpu.pid /home/student/load.txt
printf '#!/bin/bash\nwhile :; do :; done\n' > /usr/local/bin/labburn-a
printf '#!/bin/bash\nwhile :; do for i in 1 2 3 4 5 6 7 8 9 10; do :; done; sleep 0.3; done\n' > /usr/local/bin/labburn-b
cp /usr/local/bin/labburn-b /usr/local/bin/labburn-c
chmod +x /usr/local/bin/labburn-a /usr/local/bin/labburn-b /usr/local/bin/labburn-c
for h in a b c; do setsid sudo -u student -H bash -c "nohup /usr/local/bin/labburn-$h >/dev/null 2>&1 &" </dev/null >/dev/null 2>&1; done
sleep 2
EOS
)"
info "Lab process-priority is ready. Log in with: ssh ${LAB_USER}@servera"
