#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install rsyslog logrotate >/dev/null
systemctl enable --now rsyslog >/dev/null 2>&1
rm -f /etc/rsyslog.d/lab6.conf /var/log/lab6.log /var/log/lab6-err.log /etc/logrotate.d/lab6
systemctl restart rsyslog
EOS
)"
info "Lab rsyslog-rules is ready. Log in with: ssh ${LAB_USER}@servera"
