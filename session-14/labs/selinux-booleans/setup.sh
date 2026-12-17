#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install policycoreutils-python-utils >/dev/null
setenforce 1
setsebool -P httpd_can_network_connect off httpd_enable_cgi on ftpd_anon_write off 2>/dev/null || true
rm -f /home/student/httpd-bools.txt /home/student/bools-local.txt
EOS
)"
info "Lab selinux-booleans is ready. Log in with: ssh ${LAB_USER}@servera"
