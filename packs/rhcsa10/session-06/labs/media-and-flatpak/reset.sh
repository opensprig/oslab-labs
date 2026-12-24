#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /mnt/labusb 2>/dev/null || true
for d in $(losetup -j /var/lib/lab-usb.img | cut -d: -f1); do losetup -d $d; done
rm -rf /var/lib/lab-usb.img /mnt/labusb /home/student/found.txt /home/student/hello.copy
flatpak remote-delete --system --force flathub 2>/dev/null || true
EOS
)"
info "Lab media-and-flatpak cleaned up."
