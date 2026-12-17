#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl stop labping labold 2>/dev/null || true
systemctl disable labping labold 2>/dev/null || true
systemctl unmask labold 2>/dev/null || true
rm -f /etc/systemd/system/labping.service /etc/systemd/system/labold.service /etc/systemd/system/labbroken.service /var/log/labping.log /home/student/failed.txt
cat > /etc/systemd/system/labping.service <<'EOF'
[Unit]
Description=Lab ping logger
[Service]
ExecStart=/bin/bash -c 'while :; do date >> /var/log/labping.log; sleep 5; done'
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/systemd/system/labold.service <<'EOF'
[Unit]
Description=Lab old service
[Service]
ExecStart=/usr/bin/sleep 100000
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/systemd/system/labbroken.service <<'EOF'
[Unit]
Description=Lab broken service
[Service]
Type=oneshot
ExecStart=/usr/bin/false
EOF
systemctl daemon-reload
systemctl start labbroken 2>/dev/null || true
EOS
)"
info "Lab service-control is ready. Log in with: ssh ${LAB_USER}@servera"
