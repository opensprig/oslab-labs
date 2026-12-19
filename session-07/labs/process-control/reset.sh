#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
killby() { for p in $(pgrep -x "$1" || true); do if tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | grep -q -- "$2"; then kill $p || true; fi; done; }
pkill -x labhog.sh || true
killby sleep "sleep 7777"
killby sleep "sleep 6666"
rm -f /usr/local/bin/labhog.sh /home/student/hog.pid
EOS
)"
info "Lab process-control cleaned up."
