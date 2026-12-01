#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
crontab -r -u student 2>/dev/null || true
systemctl disable --now labtimer.timer 2>/dev/null || true
rm -f /etc/cron.d/labbackup /etc/systemd/system/labtimer.timer /etc/systemd/system/labtimer.service /etc/tmpfiles.d/lab.conf /usr/local/bin/labbackup.sh /tmp/labbackup.log
rm -rf /run/lab-tmp
for j in $(atq | cut -f1); do atrm $j; done
systemctl daemon-reload
EOS
)"
info "Lab scheduling-tasks cleaned up."
