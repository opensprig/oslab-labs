#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install httpd firewalld policycoreutils-python-utils >/dev/null
systemctl enable --now firewalld
systemctl disable --now httpd 2>/dev/null || true
semanage port -d -t http_port_t -p tcp 8082 2>/dev/null || true
firewall-cmd --permanent --remove-port=8082/tcp >/dev/null 2>&1 || true
firewall-cmd --remove-port=8082/tcp >/dev/null 2>&1 || true
mkdir -p /var/www/labport
echo "labport ok" > /var/www/labport/index.html
restorecon -R /var/www/labport
printf "Listen 8082\n<VirtualHost *:8082>\nDocumentRoot /var/www/labport\n<Directory /var/www/labport>\nRequire all granted\n</Directory>\n</VirtualHost>\n" > /etc/httpd/conf.d/labport.conf
EOS
)"
info "Lab firewall-ports is ready. Log in with: ssh ${LAB_USER}@servera"
