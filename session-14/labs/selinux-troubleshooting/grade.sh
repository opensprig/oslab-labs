#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading selinux-troubleshooting"

check_sudo_on 'SELinux is still enforcing' servera "$V"'[ "$(getenforce)" = Enforcing ]'
task port
check_sudo_on 'Port 8888 has the type http_port_t' servera "$V"'semanage port -l | grep -w http_port_t | grep -qw 8888'
task fcontext
check_sudo_on '/srv/labsite has a default rule' servera "$V"'semanage fcontext -l | grep -F "/srv/labsite(/.*)?" | grep -q httpd_sys_content_t'
check_sudo_on 'index.html has the label httpd_sys_content_t' servera "$V"'ls -Z /srv/labsite/index.html | grep -q httpd_sys_content_t'
task boolean
check_sudo_on 'httpd_enable_homedirs is on permanently' servera "$V"'semanage boolean -l | grep httpd_enable_homedirs | grep -Eq "\(on +, +on\)"'
task enable
check_sudo_on 'httpd is active and enabled' servera "$V"'systemctl is-active httpd && systemctl is-enabled httpd'
task test
check_sudo_on 'The site answers on port 8888' servera "$V"'curl -fs http://localhost:8888 | grep -q "labsite ok"'

summary
