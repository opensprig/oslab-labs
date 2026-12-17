#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install policycoreutils-python-utils >/dev/null
setenforce 1
semanage fcontext -d '/srv/web3(/.*)?' 2>/dev/null || true
rm -rf /srv/web3 /tmp/page.html /tmp/page2.html /home/student/labels.txt /home/student/rule.txt
mkdir /srv/web3
semanage fcontext -a -t httpd_sys_content_t '/srv/web3(/.*)?'
restorecon -R /srv/web3
for f in page page2; do echo "$f" > /tmp/$f.html; chown student:student /tmp/$f.html; done
EOS
)"
info "Lab selinux-restorecon is ready. Log in with: ssh ${LAB_USER}@servera"
