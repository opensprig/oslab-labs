#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl stop labtick.timer labtick.service 2>/dev/null || true
systemctl disable labtick.timer 2>/dev/null || true
rm -rf /etc/systemd/system/labtick.service /etc/systemd/system/labtick.timer /var/log/labtick.log /etc/tmpfiles.d/labtmp.conf /run/labtmp /home/student/timers.txt /usr/local/bin/labtick.sh
systemctl daemon-reload
EOS
)"
info "Lab timers-tmpfiles cleaned up."
