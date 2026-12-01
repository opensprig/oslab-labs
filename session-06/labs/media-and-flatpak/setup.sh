#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /mnt/labusb 2>/dev/null || true
for d in $(losetup -j /var/lib/lab-usb.img | cut -d: -f1); do losetup -d $d; done
rm -rf /var/lib/lab-usb.img /mnt/labusb /home/student/found.txt /home/student/hello.copy
dnf -y install flatpak xfsprogs >/dev/null
flatpak remote-delete --system --force flathub 2>/dev/null || true
truncate -s 200M /var/lib/lab-usb.img
mkfs.xfs -q -L LABUSB /var/lib/lab-usb.img
mkdir -p /tmp/labsrc
mount -o loop /var/lib/lab-usb.img /tmp/labsrc
mkdir -p /tmp/labsrc/docs
echo "hello from the lab disk" > /tmp/labsrc/hello.txt
echo "quarterly numbers" > /tmp/labsrc/docs/report-2025.txt
umount /tmp/labsrc
EOS
)"
info "Lab media-and-flatpak is ready. Log in with: ssh ${LAB_USER}@servera"
