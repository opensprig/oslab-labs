#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera serverb
info "Grading nfs-autofs"

check_sudo_on 'serverb runs the NFS server' serverb "$V"'systemctl is-active nfs-server'
check_sudo_on 'serverb exports /export/data' serverb "$V"'exportfs -v | grep -q /export/data'
task showmount
check_sudo_on 'exports.txt lists the export' servera "$V"'grep -q /export/data /home/student/exports.txt'
task master
check_sudo_on 'The master map points /shares to /etc/auto.lab' servera "$V"'grep -Eq "^/shares +/etc/auto.lab" /etc/auto.master.d/lab.autofs'
task map
check_sudo_on 'The map file has the data key for serverb' servera "$V"'grep -Eq "^data +.*serverb.*:/export/data" /etc/auto.lab'
task enable
check_sudo_on 'autofs is active and enabled' servera "$V"'systemctl is-active autofs && systemctl is-enabled autofs'
task use
check_sudo_on 'The share mounts on demand and has the file' servera "$V"'grep -q lab-nfs /shares/data/readme.txt'
check_sudo_on 'The mount is NFS' servera "$V"'findmnt -t nfs4,nfs /shares/data'

summary
