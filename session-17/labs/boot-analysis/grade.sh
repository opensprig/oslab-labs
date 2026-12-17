#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading boot-analysis"

task time
check_sudo_on 'boot-time.txt reports the startup time' servera "$V"'grep -q '\''Startup finished'\'' /home/student/boot-time.txt'
task chain
check_sudo_on 'chain.txt shows the critical chain' servera "$V"'grep -Eq '\''target'\'' /home/student/chain.txt && grep -q '\''@'\'' /home/student/chain.txt'
task plot
check_sudo_on 'boot.svg is an SVG image' servera "$V"'head -c 400 /home/student/boot.svg | grep -qi '\''<svg'\'''
task slow
check_sudo_on 'labslow is disabled' servera "$V"'! systemctl is-enabled labslow | grep -qx enabled'

summary
