#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading firewalld-zones"

task zone
check_sudo_on 'labzone exists and is loaded' servera "$V"'firewall-cmd --get-zones | tr '\'' '\'' '\''\n'\'' | grep -qx labzone'
task services
check_sudo_on 'labzone allows http and https permanently' servera "$V"'s=$(firewall-cmd --permanent --zone=labzone --list-services); echo "$s" | tr '\'' '\'' '\''\n'\'' | grep -qx http && echo "$s" | tr '\'' '\'' '\''\n'\'' | grep -qx https'
task port
check_sudo_on 'labzone allows 9090/tcp permanently' servera "$V"'firewall-cmd --permanent --zone=labzone --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 9090/tcp'
task source
check_sudo_on 'labzone has the source 10.99.0.0/24' servera "$V"'firewall-cmd --permanent --zone=labzone --list-sources | tr '\'' '\'' '\''\n'\'' | grep -qx 10.99.0.0/24'
task reload
check_sudo_on 'the running labzone has https, 9090/tcp and the source' servera "$V"'z=$(firewall-cmd --zone=labzone --list-all); echo "$z" | grep -q https && echo "$z" | grep -q 9090/tcp && echo "$z" | grep -q 10.99.0.0/24'
check_sudo_on 'labzone.txt was saved' servera "$V"'grep -q '\''labzone'\'' /home/student/labzone.txt'

summary
