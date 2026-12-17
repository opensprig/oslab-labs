#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install flatpak >/dev/null
flatpak remote-delete --system --force flathub 2>/dev/null || true
sudo -u student -H flatpak --user remote-delete --force flathub-user 2>/dev/null || true
rm -f /home/student/search.txt /home/student/remotes.txt
EOS
)"
info "Lab flatpak-remotes is ready. Log in with: ssh ${LAB_USER}@servera"
