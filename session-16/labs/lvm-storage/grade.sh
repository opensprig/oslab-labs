#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading lvm-storage"

task pv vg
check_sudo_on 'Volume group vglab exists' servera "$V"'vgs vglab'
task vgextend
check_sudo_on 'vglab has two physical volumes' servera "$V"'[ "$(vgs --noheadings -o pv_count vglab | tr -d " ")" = 2 ]'
task lv
check_sudo_on 'Logical volume lvdata exists' servera "$V"'lvs vglab/lvdata'
task extend
check_sudo_on 'lvdata is at least 590 MB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vglab/lvdata | tr -d " " | cut -d. -f1)" -ge 590 ]'
task mount
check_sudo_on 'lvdata has an XFS file system' servera "$V"'[ "$(lsblk -no FSTYPE /dev/vglab/lvdata)" = xfs ]'
check_sudo_on 'The file system is mounted on /lvdata' servera "$V"'findmnt /lvdata'
task extend
check_sudo_on 'The mounted file system was grown (at least 550 MB)' servera "$V"'[ "$(df -BM --output=size /lvdata | tail -1 | tr -d "M ")" -ge 550 ]'
task mount
check_sudo_on '/etc/fstab has the LV entry' servera "$V"'grep -Eq "^/dev/(vglab/lvdata|mapper/vglab-lvdata) +/lvdata +xfs" /etc/fstab'

summary
