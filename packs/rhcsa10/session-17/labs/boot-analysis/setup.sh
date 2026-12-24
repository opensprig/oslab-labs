#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl disable labslow 2>/dev/null || true
rm -f /etc/systemd/system/labslow.service /home/student/boot-time.txt /home/student/chain.txt /home/student/boot.svg
cat > /etc/systemd/system/labslow.service <<'EOF'
[Unit]
Description=Lab slow service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/sleep 20
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable labslow >/dev/null 2>&1
EOS
)"
info "Lab boot-analysis is ready. Log in with: ssh ${LAB_USER}@servera"
