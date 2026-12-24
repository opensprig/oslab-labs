#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in labping labold labmasked; do systemctl disable --now $u 2>/dev/null || true; systemctl unmask $u 2>/dev/null || true; done
dnf -y remove httpd >/dev/null 2>&1 || true
for u in labping labold labmasked; do printf "[Unit]\nDescription=Lab service %s\n[Service]\nExecStart=/usr/bin/sleep infinity\n[Install]\nWantedBy=multi-user.target\n" $u > /etc/systemd/system/$u.service; done
systemctl daemon-reload
systemctl enable --now labold
EOS
)"
info "Lab systemd-services is ready. Log in with: ssh ${LAB_USER}@servera"
