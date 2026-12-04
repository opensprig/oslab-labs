#!/usr/bin/env bash
# Give a lab VM its fixed lab address. One network adapter is used for everything:
# it keeps its automatic (DHCP/NAT) address for internet access and gets the lab address added.
# Run as root on each VM after installation:
#   sudo ./configure-network.sh workstation|servera|serverb [NIC]
# One-VM lab (laptops with 8 GB of RAM): run it on that VM with "single". The VM becomes servera, the names
# workstation and serverb point to it too, and LAB_MODE="single" is set in /etc/oslab.env for oslab:
#   sudo ./configure-network.sh single [NIC]
#
# Nothing is hard-coded. Addresses, domain and network device names come from lab.env
# (or ~/.oslab.env, /etc/oslab.env, or variables on the command line). Examples:
#   sudo LAB_NIC=ens33 ./configure-network.sh servera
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
: "${LAB_NIC:=}" "${LAB_CONN:=lab}"

vm="${1:-}"
[ -n "${2:-}" ] && LAB_NIC="$2"

name="$vm"
case "$vm" in
  workstation) ip="$WORKSTATION_IP" ;;
  servera)     ip="$SERVERA_IP" ;;
  serverb)     ip="$SERVERB_IP" ;;
  single)      ip="$SERVERA_IP"; name=servera ;;
  *) echo "Usage: sudo $0 workstation|servera|serverb|single [NIC]" >&2; exit 1 ;;
esac

[ "$(id -u)" -eq 0 ] || { echo "Run this script with sudo." >&2; exit 1; }
if [ -z "$LAB_NIC" ]; then
  LAB_NIC="$(nmcli -g DEVICE,TYPE device | awk -F: '$2=="ethernet"{print $1; exit}')"
  [ -n "$LAB_NIC" ] || { echo "No Ethernet device found. Run 'ip link' and set LAB_NIC." >&2; exit 1; }
fi
ip link show "$LAB_NIC" >/dev/null 2>&1 || { echo "Network device $LAB_NIC not found. Run 'ip link' and pass the right name (or set LAB_NIC)." >&2; exit 1; }

# Remove any existing connection profile on this device, then create ours:
# automatic (DHCP/NAT) address for internet, plus the fixed lab address.
nmcli -g NAME,DEVICE connection show | while IFS=: read -r name dev; do
  [ "$dev" = "$LAB_NIC" ] && nmcli connection delete "$name" >/dev/null
done
nmcli connection delete "$LAB_CONN" >/dev/null 2>&1 || true
nmcli connection add type ethernet ifname "$LAB_NIC" con-name "$LAB_CONN" ipv4.method auto ipv4.addresses "${ip}/${LAB_PREFIX}" ipv6.method disabled autoconnect yes >/dev/null
nmcli connection up "$LAB_CONN" >/dev/null

hostnamectl set-hostname "${name}.${LAB_DOMAIN}"

# Name resolution for the three lab machines. Any earlier lines for these names (for example from the
# kickstart) are replaced so that changed settings take effect.
sed -i -E '/[[:space:]](workstation|servera|serverb)([.[:space:]]|$)/d' /etc/hosts
if [ "$vm" = single ]; then
  # One-VM lab: every lab machine name is this VM.
  cat >> /etc/hosts <<HOSTS
${SERVERA_IP}  servera.${LAB_DOMAIN} servera
${SERVERA_IP}  workstation.${LAB_DOMAIN} workstation
${SERVERA_IP}  serverb.${LAB_DOMAIN} serverb
HOSTS
else
  cat >> /etc/hosts <<HOSTS
${WORKSTATION_IP}  workstation.${LAB_DOMAIN} workstation
${SERVERA_IP}  servera.${LAB_DOMAIN} servera
${SERVERB_IP}  serverb.${LAB_DOMAIN} serverb
HOSTS
fi

# Tell oslab which lab this is (only our own line in /etc/oslab.env is changed).
mode_mark="# lab size, set by configure-network.sh"
touch /etc/oslab.env
sed -i "/${mode_mark}\$/d" /etc/oslab.env
if [ "$vm" = single ]; then
  printf ': "${LAB_MODE:=single}"  %s\n' "$mode_mark" >> /etc/oslab.env
  echo "servera (one-VM lab): lab address ${ip}/${LAB_PREFIX} added on ${LAB_NIC} (internet stays automatic)."
  echo "The names workstation and serverb point to this VM too. Run oslab here, as ${LAB_USER:-student}."
else
  echo "${vm}: lab address ${ip}/${LAB_PREFIX} added on ${LAB_NIC} (internet stays automatic)."
fi
