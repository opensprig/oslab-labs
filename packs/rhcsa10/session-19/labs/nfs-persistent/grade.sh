#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading nfs-persistent"

task dir
check_sudo_on '/mnt/nfsdata exists' servera "$V"'test -d /mnt/nfsdata'
task fstab
check_sudo_on 'fstab has the NFS line with _netdev' servera "$V"'grep -Eq '\''^serverb:/export/data[[:space:]]+/mnt/nfsdata[[:space:]]+nfs[[:space:]]+.*_netdev'\'' /etc/fstab'
task mount
check_sudo_on '/mnt/nfsdata is mounted from serverb over NFS' servera "$V"'findmnt -n -o SOURCE,FSTYPE /mnt/nfsdata | grep -q '\''serverb:/export/data'\'' && findmnt -n -o FSTYPE /mnt/nfsdata | grep -q nfs'
task read
check_sudo_on 'nfs-readme.txt has the text from the share' servera "$V"'grep -q '\''lab-nfs share'\'' /home/student/nfs-readme.txt'
task save
check_sudo_on 'nfs-mount.txt shows the mount' servera "$V"'grep -q '\''serverb:/export/data'\'' /home/student/nfs-mount.txt'

summary
