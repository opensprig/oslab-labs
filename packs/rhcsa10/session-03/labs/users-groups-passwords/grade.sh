#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading users-groups-passwords"

task groups
check_sudo_on 'Group developers has GID 30000' servera "$V"'[ "$(getent group developers | cut -d: -f3)" = 30000 ]'
check_sudo_on 'Group ops exists' servera "$V"'getent group ops'
task alice
check_sudo_on 'alice primary group is developers' servera "$V"'[ "$(id -gn alice)" = developers ]'
task bob
check_sudo_on 'bob is a member of developers' servera "$V"'id -nG bob | tr " " "\n" | grep -qx developers'
check_sudo_on 'bob keeps his own primary group' servera "$V"'[ "$(id -gn bob)" = bob ]'
task dave
check_sudo_on 'dave is a member of ops' servera "$V"'id -nG dave | tr " " "\n" | grep -qx ops'
task passwords
check_sudo_on 'alice has a password set' servera "$V"'getent shadow alice | cut -d: -f2 | grep -q "^[$]"'
check_sudo_on 'bob has a password set' servera "$V"'getent shadow bob | cut -d: -f2 | grep -q "^[$]"'
task max
check_sudo_on 'alice maximum age is 90 days' servera "$V"'[ "$(getent shadow alice | cut -d: -f5)" = 90 ]'
check_sudo_on 'alice warning is 7 days' servera "$V"'[ "$(getent shadow alice | cut -d: -f6)" = 7 ]'
task force
check_sudo_on 'bob must change password at next login' servera "$V"'[ "$(getent shadow bob | cut -d: -f3)" = 0 ]'
task expire
# chage -E stores the date as days since 1970. Depending on its version and the VM's time zone, 2030-01-01 is stored
# as 21915 or, east of UTC, as 21914 (the day before at midnight UTC). Both mean 2030-01-01.
check_sudo_on 'dave account expires 2030-01-01' servera "$V"'d="$(getent shadow dave | cut -d: -f8)"; [ "$d" = 21915 ] || [ "$d" = 21914 ]'
task delete
check_sudo_on 'group temp-team is removed' servera "$V"'! getent group temp-team'

summary
