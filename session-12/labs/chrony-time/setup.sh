#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install chrony >/dev/null
[ -f /var/lib/lab-chrony.conf.orig ] && cp /var/lib/lab-chrony.conf.orig /etc/chrony.conf || cp /etc/chrony.conf /var/lib/lab-chrony.conf.orig
systemctl enable --now chronyd >/dev/null 2>&1
rm -f /home/student/timedate.txt /home/student/tracking.txt /home/student/sources.txt
EOS
)"
info "Lab chrony-time is ready. Log in with: ssh ${LAB_USER}@servera"
