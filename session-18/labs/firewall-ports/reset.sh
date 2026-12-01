#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl disable --now httpd 2>/dev/null || true
semanage port -d -t http_port_t -p tcp 8082 2>/dev/null || true
firewall-cmd --permanent --remove-port=8082/tcp >/dev/null 2>&1 || true
firewall-cmd --remove-port=8082/tcp >/dev/null 2>&1 || true
rm -rf /var/www/labport /etc/httpd/conf.d/labport.conf
EOS
)"
info "Lab firewall-ports cleaned up."
