#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading selinux-modes"

task status
check_sudo_on 'sestatus.txt shows the current mode' servera "$V"'grep -q '\''Current mode'\'' /home/student/sestatus.txt'
task permissive
check_sudo_on 'mode-permissive.txt says Permissive' servera "$V"'grep -qx Permissive /home/student/mode-permissive.txt'
check_sudo_on 'SELinux is enforcing now' servera "$V"'[ "$(getenforce)" = Enforcing ]'
task config
check_sudo_on 'the config file says SELINUX=enforcing' servera "$V"'grep -qx '\''SELINUX=enforcing'\'' /etc/selinux/config'
task user-label
check_sudo_on 'user-label.txt holds a context' servera "$V"'grep -Eq '\''^[a-z_]+:[a-z_]+:[a-z_]+:s0'\'' /home/student/user-label.txt'
task process-label
check_sudo_on 'sshd-label.txt shows sshd_t' servera "$V"'grep -q '\''sshd_t'\'' /home/student/sshd-label.txt'

summary
