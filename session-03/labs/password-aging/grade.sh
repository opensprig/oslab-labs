#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading password-aging"

task ravi-aging
check_sudo_on 'ravi has minimum 2, maximum 60 and warning 10' servera "$V"'[ "$(getent shadow ravi | cut -d: -f4,5,6)" = "2:60:10" ]'
task lena-change
check_sudo_on 'lena must change her password at the next login' servera "$V"'[ "$(getent shadow lena | cut -d: -f3)" = 0 ]'
task expire-date
check_sudo_on 'ravi expires on 2031-06-30' servera "$V"'e=$(( $(date -u -d 2031-06-30 +%s) / 86400 )); d=$(getent shadow ravi | cut -d: -f8); [ "$d" = "$e" ] || [ "$d" = "$((e-1))" ]'
task defaults
check_sudo_on 'PASS_MAX_DAYS is 90' servera "$V"'grep -Eq '\''^PASS_MAX_DAYS[[:space:]]+90([[:space:]]|$)'\'' /etc/login.defs'
check_sudo_on 'PASS_MIN_DAYS is 1' servera "$V"'grep -Eq '\''^PASS_MIN_DAYS[[:space:]]+1([[:space:]]|$)'\'' /etc/login.defs'
task newhire
check_sudo_on 'newhire exists' servera "$V"'id newhire'
check_sudo_on 'newhire has a 90 day maximum and 1 day minimum' servera "$V"'[ "$(getent shadow newhire | cut -d: -f4,5)" = "1:90" ]'
task save
check_sudo_on 'ravi-aging.txt shows a maximum of 60 days' servera "$V"'grep -Eq '\''Maximum.*:[[:space:]]*60'\'' /home/student/ravi-aging.txt'

summary
