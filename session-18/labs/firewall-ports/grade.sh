#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading firewall-ports"

task selinux
check_sudo_on 'Port 8082 has the type http_port_t' servera "$V"'semanage port -l | grep -w http_port_t | grep -qw 8082'
task start-httpd
check_sudo_on 'httpd is active and enabled' servera "$V"'systemctl is-active httpd && systemctl is-enabled httpd'
task firewall
check_sudo_on 'The firewall allows 8082/tcp permanently' servera "$V"'firewall-cmd --permanent --list-ports | grep -qw 8082/tcp'
check_sudo_on 'The firewall allows 8082/tcp now' servera "$V"'firewall-cmd --list-ports | grep -qw 8082/tcp'
task test
check 'The site answers from workstation' env SERVERA_IP="$SERVERA_IP" SERVERB_IP="$SERVERB_IP" bash -c 'curl -fs --max-time 5 http://$SERVERA_IP:8082 | grep -q "labport ok"'

summary
