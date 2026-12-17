#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl disable --now httpd 2>/dev/null || true
semanage fcontext -d '/srv/blog(/.*)?' 2>/dev/null || true
rm -rf /srv/blog /etc/httpd/conf.d/labblog.conf /var/lib/lab-denied-type /home/student/avc.txt /home/student/denied-type.txt
EOS
)"
info "Lab selinux-denials cleaned up."
