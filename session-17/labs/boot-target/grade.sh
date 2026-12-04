#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading boot-target"

task target
check_sudo_on 'The default target is multi-user.target' servera "$V"'[ "$(systemctl get-default)" = multi-user.target ]'
task arg
check_sudo_on 'The default boot entry has lab=boot' servera "$V"'grubby --info=DEFAULT | grep -q "lab=boot"'
task blame
check_sudo_on 'blame.txt has timing information' servera "$V"'[ "$(wc -l < /home/student/blame.txt)" -ge 3 ]'
task errors
check_sudo_on 'boot-errors.txt exists' servera "$V"'test -f /home/student/boot-errors.txt'

summary
