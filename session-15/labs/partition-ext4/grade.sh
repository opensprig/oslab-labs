#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading partition-ext4"

task part
check_sudo_on 'the disk has a GPT table' servera "$V"'parted -s "$D2" print 2>/dev/null | grep -qi "Partition Table: gpt"'
check_sudo_on 'the first partition is about 400 MiB' servera "$V"'p=${D2}1; case "$D2" in *[0-9]) p=${D2}p1;; esac; [ -b "$p" ] && s=$(blockdev --getsize64 "$p") && [ "$s" -ge 380000000 ] && [ "$s" -le 440000000 ]'
task mkfs
check_sudo_on 'the partition has an ext4 file system' servera "$V"'p=${D2}1; case "$D2" in *[0-9]) p=${D2}p1;; esac; [ "$(blkid -s TYPE -o value "$p")" = ext4 ]'
check_sudo_on 'its label is DATA2' servera "$V"'p=${D2}1; case "$D2" in *[0-9]) p=${D2}p1;; esac; [ "$(blkid -s LABEL -o value "$p")" = DATA2 ]'
task fstab
check_sudo_on 'fstab mounts LABEL=DATA2 on /data2 as ext4' servera "$V"'grep -Eq '\''^LABEL=DATA2[[:space:]]+/data2[[:space:]]+ext4'\'' /etc/fstab'
check_sudo_on '/data2 is mounted as ext4' servera "$V"'[ "$(findmnt -n -o FSTYPE /data2)" = ext4 ]'
task df
check_sudo_on 'df.txt shows /data2 as ext4' servera "$V"'grep -q '\''/data2'\'' /home/student/df.txt && grep -q ext4 /home/student/df.txt'
task fsck
check_sudo_on 'fsck.txt shows a completed check' servera "$V"'grep -q '\''Pass 5'\'' /home/student/fsck.txt'
check_sudo_on '/data2 is mounted again' servera "$V"'findmnt /data2'

summary
