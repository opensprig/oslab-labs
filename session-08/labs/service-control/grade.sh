#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading service-control"

task start-svc
check_sudo_on 'labping is active' servera "$V"'systemctl is-active labping'
task enable
check_sudo_on 'labping is enabled' servera "$V"'systemctl is-enabled labping | grep -qx enabled'
task mask
check_sudo_on 'labold is masked' servera "$V"'systemctl is-enabled labold | grep -qx masked'
task failed
check_sudo_on 'failed.txt names labbroken.service' servera "$V"'grep -q '\''labbroken'\'' /home/student/failed.txt'
task reset
check_sudo_on 'labbroken is no longer failed' servera "$V"'! systemctl is-failed labbroken'

summary
