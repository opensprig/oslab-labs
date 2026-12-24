#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading firewalld-rich-rules"

task port
check_sudo_on '8443/tcp is permanent in the default zone' servera "$V"'firewall-cmd --permanent --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 8443/tcp'
task service
check_sudo_on 'https is permanent in the default zone' servera "$V"'firewall-cmd --permanent --list-services | tr '\'' '\'' '\''\n'\'' | grep -qx https'
task rich
check_sudo_on 'the rich rule is permanent' servera "$V"'firewall-cmd --permanent --list-rich-rules | grep -q '\''192.0.2.0/24'\'' && firewall-cmd --permanent --list-rich-rules | grep -q reject'
task runtime
check_sudo_on '7777/tcp is gone after the reload' servera "$V"'! firewall-cmd --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 7777/tcp'
check_sudo_on '8443/tcp is active after the reload' servera "$V"'firewall-cmd --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 8443/tcp'
check_sudo_on 'the rich rule is active' servera "$V"'firewall-cmd --list-rich-rules | grep -q '\''192.0.2.0/24'\'''
task save
check_sudo_on 'fw-list.txt shows 8443/tcp and https' servera "$V"'grep -q 8443/tcp /home/student/fw-list.txt && grep -q https /home/student/fw-list.txt'

summary
