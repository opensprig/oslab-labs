#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading mount-by-uuid"

task attach
check_sudo_on 'the data image is attached to a loop device' servera "$V"'losetup -j /var/lib/lab-data.img | grep -q loop'
task uuid
check_sudo_on 'data-uuid.txt holds the UUID of LABDATA' servera "$V"'[ "$(tr -d "[:space:]" < /home/student/data-uuid.txt)" = "$(blkid -s UUID -o value "$(blkid -L LABDATA)")" ]'
task mount
check_sudo_on '/mnt/labdata is mounted from the LABDATA device' servera "$V"'[ "$(findmnt -n -o SOURCE /mnt/labdata)" = "$(blkid -L LABDATA)" ]'
check_sudo_on '/mnt/labdata is ext4' servera "$V"'[ "$(findmnt -n -o FSTYPE /mnt/labdata)" = ext4 ]'
task write
check_sudo_on 'notes.txt contains the text' servera "$V"'grep -qx '\''mounted by uuid'\'' /mnt/labdata/notes.txt'
task busy
check_sudo_on 'busy.txt holds the PID of the busy process' servera "$V"'p=$(tr -d "[:space:]" < /home/student/busy.txt); echo "$p" | grep -Eq "^[0-9]+$" && ls -l /proc/$p/cwd 2>/dev/null | grep -q /mnt/oldusb'
task release
check_sudo_on 'the busy process is stopped' servera "$V"'! pgrep -f '\''sleep 100000'\'''
check_sudo_on '/mnt/oldusb is unmounted' servera "$V"'! findmnt /mnt/oldusb'
check_sudo_on '/mnt/labdata is still mounted' servera "$V"'findmnt /mnt/labdata'

summary
