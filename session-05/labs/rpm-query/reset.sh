#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
sed -i '/# lab edit/d' /etc/logrotate.conf
rm -rf /home/student/rpms /home/student/pkg-owner.txt /home/student/sshd-files.txt /home/student/bash-version.txt /home/student/verify.txt /home/student/tree-files.txt /home/student/tree-check.txt
EOS
)"
info "Lab rpm-query cleaned up."
