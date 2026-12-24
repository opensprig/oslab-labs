#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading hostname-resolution"

task hosts
check_sudo_on 'labweb resolves to 10.99.0.50' servera "$V"'[ "$(getent hosts labweb | awk "{print \$1}" | head -1)" = 10.99.0.50 ]'
check_sudo_on 'labweb.example.com resolves too' servera "$V"'getent hosts labweb.example.com | grep -q 10.99.0.50'
task nss
check_sudo_on 'nss.txt holds the hosts line' servera "$V"'grep -q '\''^hosts:'\'' /home/student/nss.txt'
task resolv
check_sudo_on 'resolv.txt has a nameserver line' servera "$V"'grep -q '\''^nameserver'\'' /home/student/resolv.txt'
task pretty
check_sudo_on 'the pretty host name is Lab Server A' servera "$V"'[ "$(hostnamectl --pretty)" = "Lab Server A" ]'
check_sudo_on 'the static host name is unchanged' servera "$V"'hostnamectl --static | grep -q servera'
task ip
check_sudo_on 'servera-ip.txt holds the address of servera' servera "$V"'[ "$(tr -d "[:space:]" < /home/student/servera-ip.txt)" = "$(getent hosts servera | awk "{print \$1}" | head -1)" ]'

summary
