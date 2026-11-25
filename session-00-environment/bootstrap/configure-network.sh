#!/usr/bin/env bash
# Give a lab VM its fixed address on the host-only lab network.
# Run as root on each VM after installation:
#   sudo ./configure-network.sh workstation|servera|serverb [LAB_NIC] [NAT_NIC]
# Adapter order in VMware: adapter 1 = NAT (default ens160), adapter 2 = host-only (default ens192).
set -euo pipefail

vm="${1:-}"
lab_nic="${2:-ens192}"
nat_nic="${3:-ens160}"

case "$vm" in
  workstation) ip=172.25.250.9 ;;
  servera)     ip=172.25.250.10 ;;
  serverb)     ip=172.25.250.11 ;;
  *) echo "Usage: sudo $0 workstation|servera|serverb [LAB_NIC] [NAT_NIC]" >&2; exit 1 ;;
esac

[ "$(id -u)" -eq 0 ] || { echo "Run this script with sudo." >&2; exit 1; }
for nic in "$lab_nic" "$nat_nic"; do
  ip link show "$nic" >/dev/null 2>&1 || { echo "Network device $nic not found. Run 'ip link' and pass the right names." >&2; exit 1; }
done

# Remove any existing connection profile on these two devices, then create ours.
for nic in "$lab_nic" "$nat_nic"; do
  nmcli -g NAME,DEVICE connection show | while IFS=: read -r name dev; do
    [ "$dev" = "$nic" ] && nmcli connection delete "$name" >/dev/null
  done
done
nmcli connection delete lab >/dev/null 2>&1 || true
nmcli connection delete internet >/dev/null 2>&1 || true

nmcli connection add type ethernet ifname "$nat_nic" con-name internet ipv4.method auto ipv6.method disabled autoconnect yes >/dev/null
nmcli connection add type ethernet ifname "$lab_nic" con-name lab ipv4.method manual ipv4.addresses "${ip}/24" ipv6.method disabled autoconnect yes >/dev/null
nmcli connection up internet >/dev/null
nmcli connection up lab >/dev/null

hostnamectl set-hostname "${vm}.lab.example.com"

# Make sure the three names resolve (the kickstart already adds them; this repairs a manual install).
if ! grep -q 'servera.lab.example.com' /etc/hosts; then
  cat >> /etc/hosts <<'HOSTS'
172.25.250.9   workstation.lab.example.com workstation
172.25.250.10  servera.lab.example.com servera
172.25.250.11  serverb.lab.example.com serverb
HOSTS
fi

echo "${vm}: lab address ${ip}/24 on ${lab_nic}, internet on ${nat_nic}."
