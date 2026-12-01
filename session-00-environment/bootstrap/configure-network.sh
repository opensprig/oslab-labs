#!/usr/bin/env bash
# Give a lab VM its fixed address on the host-only lab network.
# Run as root on each VM after installation:
#   sudo ./configure-network.sh workstation|servera|serverb [LAB_NIC] [NAT_NIC]
#
# Nothing is hard-coded. Addresses, domain and network device names come from lab.env
# (or ~/.oslab.env, /etc/oslab.env, or variables on the command line). Examples:
#   sudo LAB_NIC=ens33 NAT_NIC=ens32 ./configure-network.sh servera
#   sudo LAB_SUBNET=192.168.56 ./configure-network.sh workstation
# If this script is run alone (downloaded with curl), download lab.env into the same folder first.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Read overrides first so they win; lab.env then fills in anything still unset.
for f in "${OSLAB_ENV:-}" "${SUDO_USER:+$(getent passwd "$SUDO_USER" | cut -d: -f6)/.oslab.env}" /root/.oslab.env /etc/oslab.env \
         "$here/lab.env" "$here/../../lab.env"; do
  # shellcheck disable=SC1090
  [ -n "$f" ] && [ -f "$f" ] && . "$f"
done
# Fallback defaults when no lab.env was found anywhere.
: "${LAB_DOMAIN:=lab.example.com}" "${LAB_SUBNET:=172.25.250}" "${LAB_PREFIX:=24}"
: "${WORKSTATION_IP:=${LAB_SUBNET}.9}" "${SERVERA_IP:=${LAB_SUBNET}.10}" "${SERVERB_IP:=${LAB_SUBNET}.11}"
: "${LAB_NIC:=ens192}" "${NAT_NIC:=ens160}" "${LAB_CONN:=lab}" "${NAT_CONN:=internet}"

vm="${1:-}"
[ -n "${2:-}" ] && LAB_NIC="$2"
[ -n "${3:-}" ] && NAT_NIC="$3"

case "$vm" in
  workstation) ip="$WORKSTATION_IP" ;;
  servera)     ip="$SERVERA_IP" ;;
  serverb)     ip="$SERVERB_IP" ;;
  *) echo "Usage: sudo $0 workstation|servera|serverb [LAB_NIC] [NAT_NIC]" >&2; exit 1 ;;
esac

[ "$(id -u)" -eq 0 ] || { echo "Run this script with sudo." >&2; exit 1; }
for nic in "$LAB_NIC" "$NAT_NIC"; do
  ip link show "$nic" >/dev/null 2>&1 || { echo "Network device $nic not found. Run 'ip link' and pass the right names (or set LAB_NIC / NAT_NIC)." >&2; exit 1; }
done

# Remove any existing connection profile on these two devices, then create ours.
for nic in "$LAB_NIC" "$NAT_NIC"; do
  nmcli -g NAME,DEVICE connection show | while IFS=: read -r name dev; do
    [ "$dev" = "$nic" ] && nmcli connection delete "$name" >/dev/null
  done
done
nmcli connection delete "$LAB_CONN" >/dev/null 2>&1 || true
nmcli connection delete "$NAT_CONN" >/dev/null 2>&1 || true

nmcli connection add type ethernet ifname "$NAT_NIC" con-name "$NAT_CONN" ipv4.method auto ipv6.method disabled autoconnect yes >/dev/null
nmcli connection add type ethernet ifname "$LAB_NIC" con-name "$LAB_CONN" ipv4.method manual ipv4.addresses "${ip}/${LAB_PREFIX}" ipv6.method disabled autoconnect yes >/dev/null
nmcli connection up "$NAT_CONN" >/dev/null
nmcli connection up "$LAB_CONN" >/dev/null

hostnamectl set-hostname "${vm}.${LAB_DOMAIN}"

# Name resolution for the three lab machines. Any earlier lines for these names (for example from the
# kickstart) are replaced so that changed settings take effect.
sed -i -E '/[[:space:]](workstation|servera|serverb)([.[:space:]]|$)/d' /etc/hosts
cat >> /etc/hosts <<HOSTS
${WORKSTATION_IP}  workstation.${LAB_DOMAIN} workstation
${SERVERA_IP}  servera.${LAB_DOMAIN} servera
${SERVERB_IP}  serverb.${LAB_DOMAIN} serverb
HOSTS

echo "${vm}: lab address ${ip}/${LAB_PREFIX} on ${LAB_NIC}, internet on ${NAT_NIC}."
