#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading umask-defaults"

task current
check_sudo_on 'umask.txt holds the default umask (002 or 022)' servera "$V"'u=$(tr -d "[:space:]" < /home/student/umask.txt | sed "s/^0*//"); cur=$(su - student -c umask 2>/dev/null | tr -d "[:space:]" | sed "s/^0*//"); [ "$u" = 2 ] || [ "$u" = 22 ] || { [ -n "$u" ] && [ "$u" = "$cur" ]; }'
task umask027
check_sudo_on 'a.txt has mode 640' servera "$V"'[ "$(stat -c %a /home/student/umaskdemo/a.txt)" = 640 ]'
check_sudo_on 'd has mode 750' servera "$V"'[ "$(stat -c %a /home/student/umaskdemo/d)" = 750 ]'
task umask077
check_sudo_on 'b.txt has mode 600' servera "$V"'[ "$(stat -c %a /home/student/umaskdemo/b.txt)" = 600 ]'
task dana
check_sudo_on '/home/dana/.bashrc sets umask 027' servera "$V"'grep -Eq '\''^umask[[:space:]]+0?27'\'' /home/dana/.bashrc'
check_sudo_on '.bashrc is still owned by dana' servera "$V"'[ "$(stat -c %U /home/dana/.bashrc)" = dana ]'
task system
check_sudo_on '/etc/profile.d/lab-umask.sh sets umask 027' servera "$V"'grep -Eq '\''^umask[[:space:]]+0?27'\'' /etc/profile.d/lab-umask.sh'

summary
