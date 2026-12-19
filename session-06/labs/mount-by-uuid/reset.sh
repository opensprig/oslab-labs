#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
systemctl stop lab-busy.service 2>/dev/null || true
systemctl reset-failed lab-busy.service 2>/dev/null || true
for p in $(pgrep -x sleep || true); do case "$(readlink /proc/$p/cwd 2>/dev/null)" in /mnt/oldusb*) kill $p || true;; esac; done
umount /mnt/oldusb 2>/dev/null || true
umount /mnt/labdata 2>/dev/null || true
for img in /var/lib/lab-data.img /var/lib/lab-old.img; do for d in $(losetup -j $img | cut -d: -f1); do losetup -d $d; done; done
rm -rf /var/lib/lab-data.img /var/lib/lab-old.img /mnt/labdata /mnt/oldusb /home/student/data-uuid.txt /home/student/busy.txt
EOS
)"
info "Lab mount-by-uuid cleaned up."
