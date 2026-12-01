#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in labping labold labmasked; do systemctl disable --now $u 2>/dev/null || true; systemctl unmask $u 2>/dev/null || true; rm -f /etc/systemd/system/$u.service; done
systemctl daemon-reload
dnf -y remove httpd >/dev/null 2>&1 || true
EOS
)"
info "Lab systemd-services cleaned up."
