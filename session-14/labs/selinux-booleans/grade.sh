#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading selinux-booleans"

task list
check_sudo_on 'httpd-bools.txt lists httpd_can_network_connect' servera "$V"'grep -q '\''httpd_can_network_connect'\'' /home/student/httpd-bools.txt'
task permanent
check_sudo_on 'httpd_can_network_connect is on now' servera "$V"'getsebool httpd_can_network_connect | grep -q -- '\''--> on'\'''
check_sudo_on 'and it is on in the stored policy' servera "$V"'semanage boolean -l | grep '\''^httpd_can_network_connect '\'' | grep -Eq '\''\(on[[:space:]]*,[[:space:]]*on\)'\'''
task runtime
check_sudo_on 'ftpd_anon_write is on now' servera "$V"'getsebool ftpd_anon_write | grep -q -- '\''--> on'\'''
check_sudo_on 'but its stored default is still off' servera "$V"'semanage boolean -l | grep '\''^ftpd_anon_write '\'' | grep -Eq '\''\(on[[:space:]]*,[[:space:]]*off\)'\'''
task off
check_sudo_on 'httpd_enable_cgi is off now and in the stored policy' servera "$V"'getsebool httpd_enable_cgi | grep -q -- '\''--> off'\'' && semanage boolean -l | grep '\''^httpd_enable_cgi '\'' | grep -Eq '\''\(off[[:space:]]*,[[:space:]]*off\)'\'''
task local
check_sudo_on 'bools-local.txt lists the two changed booleans' servera "$V"'grep -q httpd_can_network_connect /home/student/bools-local.txt && grep -q httpd_enable_cgi /home/student/bools-local.txt'

summary
