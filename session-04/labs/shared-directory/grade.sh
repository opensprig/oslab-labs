#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading shared-directory"

task create
check_sudo_on '/srv/devshare has group dev and mode 2770' servera "$V"'[ "$(stat -c "%G %a" /srv/devshare)" = "dev 2770" ]'
check_sudo_on 'a file made by liam inherits the group dev' servera "$V"'sudo -u liam touch /srv/devshare/gtest && r=$(stat -c %G /srv/devshare/gtest); rm -f /srv/devshare/gtest; [ "$r" = dev ]'
task drop
check_sudo_on 'drop has group dev and mode 3770' servera "$V"'[ "$(stat -c "%G %a" /srv/devshare/drop)" = "dev 3770" ]'
check_sudo_on 'noor cannot delete a file owned by liam in drop' servera "$V"'sudo -u liam touch /srv/devshare/drop/l.txt; sudo -u noor rm -f /srv/devshare/drop/l.txt 2>/dev/null; r=1; [ -e /srv/devshare/drop/l.txt ] && r=0; rm -f /srv/devshare/drop/l.txt; [ "$r" = 0 ]'
task acl
check_sudo_on 'guest has an r-x ACL entry on /srv/devshare' servera "$V"'getfacl -p /srv/devshare | grep -q '\''^user:guest:r-x'\'''
check_sudo_on 'guest can read but not write in /srv/devshare' servera "$V"'sudo -u guest test -r /srv/devshare && ! sudo -u guest test -w /srv/devshare'
task suid
check_sudo_on 'suid.txt lists /usr/bin/passwd' servera "$V"'grep -qx /usr/bin/passwd /home/student/suid.txt'

summary
