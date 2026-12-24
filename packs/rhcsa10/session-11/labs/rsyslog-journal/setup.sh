#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install rsyslog >/dev/null
systemctl enable --now rsyslog
rm -f /etc/rsyslog.d/lab.conf /var/log/lab5.log /home/student/journal-find.txt /home/student/errors.txt
systemctl restart rsyslog
EOS
)"
info "Lab rsyslog-journal is ready. Log in with: ssh ${LAB_USER}@servera"
