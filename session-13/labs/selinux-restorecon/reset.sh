#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
semanage fcontext -d '/srv/web3(/.*)?' 2>/dev/null || true
rm -rf /srv/web3 /tmp/page.html /tmp/page2.html /home/student/labels.txt /home/student/rule.txt
EOS
)"
info "Lab selinux-restorecon cleaned up."
