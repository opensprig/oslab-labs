#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading selinux-denials"

task avc
check_sudo_on 'avc.txt has an AVC denial for httpd' servera "$V"'grep -q '\''avc:  denied'\'' /home/student/avc.txt && grep -q '\''httpd_t'\'' /home/student/avc.txt'
task type
check_sudo_on 'denied-type.txt holds the type that was denied' servera "$V"'[ "$(tr -d "[:space:]" < /home/student/denied-type.txt)" = "$(cat /var/lib/lab-denied-type)" ]'
task fix
check_sudo_on 'the default rule exists' servera "$V"'semanage fcontext -l | grep -F '\''/srv/blog'\'' | grep -q httpd_sys_content_t'
check_sudo_on 'index.html has the type httpd_sys_content_t' servera "$V"'ls -Z /srv/blog/index.html | grep -q httpd_sys_content_t'
task test
check_sudo_on 'the page is served' servera "$V"'curl -s http://localhost/blog/ | grep -q "blog page"'
check_sudo_on 'SELinux is still enforcing' servera "$V"'[ "$(getenforce)" = Enforcing ]'

summary
