#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading selinux-contexts"

check_sudo_on 'SELinux is enforcing now' servera "$V"'[ "$(getenforce)" = Enforcing ]'
check_sudo_on 'SELinux is enforcing in the config file' servera "$V"'grep -q "^SELINUX=enforcing" /etc/selinux/config'
task rule
check_sudo_on 'A default rule exists for /web' servera "$V"'semanage fcontext -l | grep -F "/web(/.*)?" | grep -q httpd_sys_content_t'
task apply
check_sudo_on '/web/index.html has the label httpd_sys_content_t' servera "$V"'ls -Z /web/index.html | grep -q httpd_sys_content_t'
task after
check_sudo_on 'context.txt shows the new label' servera "$V"'grep -q httpd_sys_content_t /home/student/context.txt'

summary
