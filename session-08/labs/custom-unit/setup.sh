#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl stop labhello 2>/dev/null || true
systemctl disable labhello 2>/dev/null || true
rm -rf /etc/systemd/system/labhello.service /etc/systemd/system/labhello.service.d /var/log/labhello.log /home/student/labhello-unit.txt
cat > /usr/local/bin/labhello.sh <<'EOF'
#!/bin/bash
while :; do echo "hello $(date +%T)" >> /var/log/labhello.log; sleep 5; done
EOF
chmod +x /usr/local/bin/labhello.sh
systemctl daemon-reload
EOS
)"
info "Lab custom-unit is ready. Log in with: ssh ${LAB_USER}@servera"
