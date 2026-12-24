#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading autofs-wildcard"

task master
check_sudo_on 'homes.autofs maps /remote to /etc/auto.homes' servera "$V"'grep -Eq '\''^/remote[[:space:]]+/etc/auto.homes'\'' /etc/auto.master.d/homes.autofs'
task map
check_sudo_on 'auto.homes has the wildcard line' servera "$V"'grep -Eq '\''^\*[[:space:]]+-rw,sync[[:space:]]+serverb:/export/homes/&'\'' /etc/auto.homes'
task enable
check_sudo_on 'autofs is active' servera "$V"'systemctl is-active autofs'
check_sudo_on 'autofs is enabled' servera "$V"'systemctl is-enabled autofs | grep -qx enabled'
task user1
check_sudo_on 'user1.txt has the text from serverb' servera "$V"'grep -q '\''hello user1'\'' /home/student/user1.txt'
check_sudo_on 'the map works now for user1' servera "$V"'grep -q '\''hello user1'\'' /remote/user1/hello.txt'
task user2
check_sudo_on 'user2.txt has the text from serverb' servera "$V"'grep -q '\''hello user2'\'' /home/student/user2.txt'
check_sudo_on 'the map works now for user2' servera "$V"'grep -q '\''hello user2'\'' /remote/user2/hello.txt'

summary
