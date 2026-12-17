#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading boot-targets-grub"

task default
check_sudo_on 'default-target.txt holds the default target' servera "$V"'grep -Eq '\''^(multi-user|graphical)\.target$'\'' /home/student/default-target.txt'
task targets
check_sudo_on 'targets.txt lists multi-user.target' servera "$V"'grep -q '\''multi-user.target'\'' /home/student/targets.txt'
task deps
check_sudo_on 'deps.txt shows the dependency tree of multi-user.target' servera "$V"'grep -q '\''multi-user.target'\'' /home/student/deps.txt && [ "$(wc -l < /home/student/deps.txt)" -ge 5 ]'
task grub
check_sudo_on '/etc/default/grub has GRUB_TIMEOUT=10' servera "$V"'grep -qx '\''GRUB_TIMEOUT=10'\'' /etc/default/grub'
check_sudo_on 'grub.cfg uses a timeout of 10' servera "$V"'grep -Eq '\''^[[:space:]]*set timeout=10'\'' /boot/grub2/grub.cfg'
task grubby
check_sudo_on 'grubby.txt describes the default kernel' servera "$V"'grep -q '\''^kernel='\'' /home/student/grubby.txt'

summary
