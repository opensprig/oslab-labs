#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading lvm-swap"

task vg
check_sudo_on 'vgswap exists' servera "$V"'vgs vgswap >/dev/null 2>&1'
task lv
check_sudo_on 'lvswap exists with 200 MiB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgswap/lvswap 2>/dev/null | tr -d " " | cut -d. -f1)" = 200 ]'
task activate
check_sudo_on 'the volume is active swap' servera "$V"'swapon --noheadings --show=NAME | grep -qx "$(readlink -f /dev/vgswap/lvswap)"'
check_sudo_on 'fstab has the swap line' servera "$V"'grep -Eq '\''^/dev/vgswap/lvswap[[:space:]]+none[[:space:]]+swap'\'' /etc/fstab'
task extend
check_sudo_on 'lvswap is now 300 MiB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgswap/lvswap | tr -d " " | cut -d. -f1)" = 300 ]'
check_sudo_on 'and it is active swap of about 300 MiB' servera "$V"'s=$(swapon --noheadings --bytes --show=NAME,SIZE | awk -v d="$(readlink -f /dev/vgswap/lvswap)" "\$1==d{print \$2}"); [ -n "$s" ] && [ "$s" -ge 300000000 ]'
task save
check_sudo_on 'swap-lv.txt lists the volume' servera "$V"'grep -Eq '\''dm-|vgswap'\'' /home/student/swap-lv.txt'

summary
