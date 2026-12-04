#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading basic-storage"

task look parts
check_sudo_on 'The disk has a GPT label' servera "$V"'parted -s "$D1" print | grep -qi "Partition Table: gpt"'
task parts
check_sudo_on 'Partition 1 is about 500 MB' servera "$V"'[ "$(lsblk -bno SIZE ${D1}1)" -ge 500000000 ]'
task xfs
check_sudo_on 'Partition 1 has an XFS file system' servera "$V"'[ "$(lsblk -no FSTYPE ${D1}1)" = xfs ]'
task mount
check_sudo_on '/data is mounted from partition 1' servera "$V"'[ "$(findmnt -no SOURCE /data)" = ${D1}1 ]'
check_sudo_on '/etc/fstab mounts /data by UUID' servera "$V"'grep -Eq "^UUID=$(blkid -s UUID -o value ${D1}1) +/data +xfs" /etc/fstab'
task swap
check_sudo_on 'Partition 2 is active swap' servera "$V"'swapon --show --noheadings | grep -q "${D1}2"'
check_sudo_on '/etc/fstab has the swap entry by UUID' servera "$V"'grep -Eq "^UUID=$(blkid -s UUID -o value ${D1}2) +none +swap" /etc/fstab'

summary
