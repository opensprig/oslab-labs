#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading selinux-restorecon"

task move
check_sudo_on 'page.html is in /srv/web3' servera "$V"'test -f /srv/web3/page.html'
task restore
check_sudo_on 'page.html has the type httpd_sys_content_t' servera "$V"'ls -Z /srv/web3/page.html | grep -q httpd_sys_content_t'
task copy
check_sudo_on 'page2.html has the type httpd_sys_content_t' servera "$V"'ls -Z /srv/web3/page2.html | grep -q httpd_sys_content_t'
task list
check_sudo_on 'labels.txt shows both files with httpd_sys_content_t' servera "$V"'[ "$(grep -c httpd_sys_content_t /home/student/labels.txt)" -ge 2 ]'
task rule
check_sudo_on 'rule.txt has the rule for /srv/web3' servera "$V"'grep -q '\''web3'\'' /home/student/rule.txt && grep -q httpd_sys_content_t /home/student/rule.txt'

summary
