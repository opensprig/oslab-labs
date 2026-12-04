#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"
# Partition names: /dev/sdb1, or /dev/nvme0n2p1 for an NVMe disk.
V="${V}P1=$(printf %q "$(lab_part "$LAB_DISK1" 1)");P2=$(printf %q "$(lab_part "$LAB_DISK1" 2)");"

need_hosts servera
info "Grading basic-storage"

task look parts
check_sudo_on 'The disk has a GPT label' servera "$V"'parted -s "$D1" print | grep -qi "Partition Table: gpt"'
task parts
check_sudo_on 'Partition 1 is about 500 MB' servera "$V"'[ "$(lsblk -bno SIZE $P1)" -ge 500000000 ]'
task xfs
check_sudo_on 'Partition 1 has an XFS file system' servera "$V"'[ "$(lsblk -no FSTYPE $P1)" = xfs ]'
task mount
check_sudo_on '/data is mounted from partition 1' servera "$V"'[ "$(findmnt -no SOURCE /data)" = $P1 ]'
check_sudo_on '/etc/fstab mounts /data by UUID' servera "$V"'grep -Eq "^UUID=$(blkid -s UUID -o value $P1) +/data +xfs" /etc/fstab'
task swap
check_sudo_on 'Partition 2 is active swap' servera "$V"'swapon --show --noheadings | grep -q "$P2"'
check_sudo_on '/etc/fstab has the swap entry by UUID' servera "$V"'grep -Eq "^UUID=$(blkid -s UUID -o value $P2) +none +swap" /etc/fstab'

summary
