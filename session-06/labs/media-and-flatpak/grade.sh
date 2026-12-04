#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading media-and-flatpak"

task attach
check_sudo_on 'The disk image is attached as a loop device' servera "$V"'losetup -j /var/lib/lab-usb.img | grep -q loop'
task mount
check_sudo_on 'It is mounted on /mnt/labusb' servera "$V"'findmnt /mnt/labusb'
task identify mount
check_sudo_on 'The mounted filesystem is XFS' servera "$V"'[ "$(findmnt -no FSTYPE /mnt/labusb)" = xfs ]'
task find
check_sudo_on 'found.txt holds the path of report-2025.txt' servera "$V"'grep -qx /mnt/labusb/docs/report-2025.txt /home/student/found.txt'
task copy
check_sudo_on 'hello.copy has the file content' servera "$V"'grep -q "hello from the lab disk" /home/student/hello.copy'
task flatpak
check_sudo_on 'The flathub remote exists' servera "$V"'flatpak remotes | grep -q flathub'

summary
