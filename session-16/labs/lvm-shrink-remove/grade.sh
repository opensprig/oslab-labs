#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading lvm-shrink-remove"

task vg
check_sudo_on 'the volume group vgtmp exists on the disk' servera "$V"'vgs vgtmp >/dev/null 2>&1 && pvs --noheadings -o pv_name,vg_name | grep -q "$D2.*vgtmp"'
task lvs
check_sudo_on 'lvdata exists with about 400 MiB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgtmp/lvdata 2>/dev/null | tr -d " " | cut -d. -f1)" = 400 ]'
check_sudo_on 'lvold exists with about 100 MiB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgtmp/lvold 2>/dev/null | tr -d " " | cut -d. -f1)" = 100 ]'
task fs
check_sudo_on 'lvdata is mounted on /lvtmp as ext4' servera "$V"'[ "$(findmnt -n -o FSTYPE /lvtmp)" = ext4 ]'
task shrink
check_sudo_on 'lvdata is now 250 MiB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgtmp/lvdata | tr -d " " | cut -d. -f1)" = 250 ]'
check_sudo_on 'the file system is still mounted on /lvtmp' servera "$V"'findmnt /lvtmp'
task rename
check_sudo_on 'lvarchive exists and lvold does not' servera "$V"'lvs vgtmp/lvarchive >/dev/null 2>&1 && ! lvs vgtmp/lvold >/dev/null 2>&1'
task review
check_sudo_on 'lvs.txt lists lvdata and lvarchive' servera "$V"'grep -q lvdata /home/student/lvs.txt && grep -q lvarchive /home/student/lvs.txt'

summary
