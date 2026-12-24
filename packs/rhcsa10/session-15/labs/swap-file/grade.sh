#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading swap-file"

task create
check_sudo_on '/swapfile is at least 256 MiB' servera "$V"'[ -f /swapfile ] && [ "$(stat -c %s /swapfile)" -ge 268435456 ]'
task secure
check_sudo_on '/swapfile has mode 600 and belongs to root' servera "$V"'[ "$(stat -c "%a %U" /swapfile)" = "600 root" ]'
check_sudo_on '/swapfile has a swap signature' servera "$V"'[ "$(blkid -s TYPE -o value /swapfile)" = swap ]'
task on
check_sudo_on '/swapfile is active with priority 10' servera "$V"'swapon --noheadings --show=NAME,PRIO | grep -Eq '\''^/swapfile[[:space:]]+10$'\'''
task fstab
check_sudo_on 'fstab has the swap line with pri=10' servera "$V"'grep -Eq '\''^/swapfile[[:space:]]+none[[:space:]]+swap[[:space:]]+.*pri=10'\'' /etc/fstab'
task save
check_sudo_on 'swap.txt lists /swapfile' servera "$V"'grep -q '\''/swapfile'\'' /home/student/swap.txt'

summary
