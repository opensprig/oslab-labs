#!/usr/bin/env bash
# Fix the basic settings of ONE lab VM, as root. `oslab doctor` runs it on the VM you work on and, over SSH, on
# servera and serverb, after you agree (or with `oslab doctor --fix`). It changes only what is wrong and prints a
# FIXED line for each change, and a TODO line for what a person has to do. Running it again changes nothing.
#   bash fix-node.sh ROLE      ROLE = workstation | servera | serverb | single (the one-VM lab)
# Settings come from the variables below; oslab fills them in from lab.env.
set -uo pipefail

: "${LAB_USER:=student}" "${LAB_DOMAIN:=lab.example.com}" "${LAB_PREFIX:=24}"
: "${WORKSTATION_IP:=172.25.250.9}" "${SERVERA_IP:=172.25.250.10}" "${SERVERB_IP:=172.25.250.11}"
: "${LAB_NIC:=}" "${REQUIRE_SELINUX_ENFORCING:=yes}"
# The oslab command to install in /usr/local/bin (only on the VM that holds the labs).
: "${OSLAB_LINK:=}"
# Only the VM oslab runs on gets a missing lab address added (the others are reached through theirs).
: "${OSLAB_LOCAL:=no}"
# Where /etc is (tests point this at a copy).
ETC="${OSLAB_FIX_ETC:-/etc}"

role="${1:-}"
case "$role" in
  workstation) name=workstation; ip="$WORKSTATION_IP" ;;
  servera|single) name=servera; ip="$SERVERA_IP" ;;
  serverb) name=serverb; ip="$SERVERB_IP" ;;
  *) echo "Usage: bash fix-node.sh workstation|servera|serverb|single" >&2; exit 2 ;;
esac
[ "$(id -u)" -eq 0 ] || [ -n "${OSLAB_FIX_ETC:-}" ] || { echo "fix-node.sh must run as root." >&2; exit 1; }

changed=0
fixed() { printf '  [ FIXED ] %s: %s\n' "$name" "$1"; changed=$((changed + 1)); }
todo()  { printf '  [ TODO ] %s: %s\n' "$name" "$1"; }
has_ip() { ip -o -4 addr show 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | grep -qxF "$1"; }

# 1. sudo without a password for the lab user, as the kickstart sets it. The rule is checked with visudo first.
if id "$LAB_USER" >/dev/null 2>&1 && ! runuser -u "$LAB_USER" -- sudo -n true >/dev/null 2>&1; then
  target="$ETC/sudoers.d/$LAB_USER"
  # Keep a rule file someone else wrote: ours goes in a file read after it, so it wins.
  [ -e "$target" ] && ! grep -q 'NOPASSWD: ALL' "$target" && target="$ETC/sudoers.d/zz-oslab-$LAB_USER"
  tmp="$(mktemp)"
  printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$LAB_USER" > "$tmp"
  if visudo -cqf "$tmp" >/dev/null 2>&1 && install -m 0440 "$tmp" "$target" 2>/dev/null; then
    fixed "$LAB_USER can use sudo without a password"
  else
    todo "could not add the sudo rule; as root run: echo '$LAB_USER ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/$LAB_USER"
  fi
  rm -f "$tmp"
fi

# 2. The lab address, beside the automatic (NAT) address on the same adapter. Only on the VM oslab runs on, and never
# in the one-VM lab: there the VM keeps its own address and the names point to it (its network is not changed).
if [ "$role" = single ]; then
  has_ip "$ip" || todo "this VM does not have the address $ip that the lab uses; set SERVERA_IP in ~/.oslab.env to one 'ip -4 addr' shows, or remove it there"
elif ! has_ip "$ip"; then
  if [ "$OSLAB_LOCAL" = yes ]; then
    dev="${LAB_NIC:-$(ip -o -4 route show default 2>/dev/null | awk '{print $5; exit}')}"
    con="$([ -n "$dev" ] && nmcli -g GENERAL.CONNECTION device show "$dev" 2>/dev/null)"
    if [ -n "$con" ] && nmcli connection modify "$con" +ipv4.addresses "$ip/$LAB_PREFIX" 2>/dev/null; then
      # Apply it without restarting the connection (a restart would drop SSH sessions).
      nmcli device reapply "$dev" >/dev/null 2>&1 || ip addr add "$ip/$LAB_PREFIX" dev "$dev" 2>/dev/null
      if has_ip "$ip"; then fixed "lab address $ip/$LAB_PREFIX added on $dev"; else todo "the lab address $ip did not come up; run: bash configure-network.sh $role"; fi
    else
      todo "no network connection to add $ip to; as root run: bash configure-network.sh $role"
    fi
  else
    todo "this VM does not have its lab address $ip; on its console, as root run: bash configure-network.sh $role"
  fi
fi

# 3. The host name (only on a VM that has its own lab address, so a wrong name lookup never renames the wrong VM).
if has_ip "$ip" && [ "$(hostname 2>/dev/null)" != "$name.$LAB_DOMAIN" ]; then
  if hostnamectl set-hostname "$name.$LAB_DOMAIN" 2>/dev/null; then fixed "host name set to $name.$LAB_DOMAIN"
  else todo "could not set the host name; run: hostnamectl set-hostname $name.$LAB_DOMAIN"; fi
fi

# 4. The three machine names in /etc/hosts (in the one-VM lab all three are this VM's own address).
if [ "$role" = single ]; then
  want="$SERVERA_IP  servera.$LAB_DOMAIN servera
$SERVERA_IP  workstation.$LAB_DOMAIN workstation
$SERVERA_IP  serverb.$LAB_DOMAIN serverb"
else
  want="$WORKSTATION_IP  workstation.$LAB_DOMAIN workstation
$SERVERA_IP  servera.$LAB_DOMAIN servera
$SERVERB_IP  serverb.$LAB_DOMAIN serverb"
fi
# addr_of NAME : the address /etc/hosts gives NAME (the first line naming it), or nothing.
addr_of() { awk -v n="$1" '$1 !~ /^#/ { for (i = 2; i <= NF; i++) if ($i == n) { print $1; exit } }' "$ETC/hosts" 2>/dev/null; }
hosts_ok=yes
while read -r want_ip fqdn short; do
  [ "$(addr_of "$fqdn")" = "$want_ip" ] && [ "$(addr_of "$short")" = "$want_ip" ] || hosts_ok=no
done <<< "$want"
if [ "$hosts_ok" = no ]; then
  sed -i -E '/[[:space:]](workstation|servera|serverb)([.[:space:]]|$)/d' "$ETC/hosts"
  printf '%s\n' "$want" >> "$ETC/hosts"
  if [ "$role" = single ]; then fixed "the names workstation, servera and serverb point to this VM ($ip)"
  else fixed "the names workstation, servera and serverb point to the lab addresses"; fi
fi

# 5. SELinux enforcing, now and after a restart.
if [ "$REQUIRE_SELINUX_ENFORCING" = yes ] && command -v getenforce >/dev/null 2>&1; then
  case "$(getenforce 2>/dev/null)" in
    Permissive)
      if setenforce 1 2>/dev/null; then fixed "SELinux is enforcing"; else todo "could not switch SELinux to enforcing"; fi ;;
    Disabled)
      todo "SELinux is disabled. Run: grubby --update-kernel ALL --remove-args selinux; set SELINUX=enforcing in /etc/selinux/config; touch /.autorelabel; reboot (the relabel takes a few minutes)" ;;
  esac
  if [ -f "$ETC/selinux/config" ] && ! grep -q '^SELINUX=enforcing' "$ETC/selinux/config" && [ "$(getenforce 2>/dev/null)" = Enforcing ]; then
    sed -i -E 's/^SELINUX=.*/SELINUX=enforcing/' "$ETC/selinux/config" && fixed "SELinux stays enforcing after a restart"
  fi
fi

# 6. Time kept by chronyd (registration and repositories need a correct clock).
if systemctl cat chronyd >/dev/null 2>&1; then
  if ! systemctl is-active chronyd >/dev/null 2>&1 || ! systemctl is-enabled chronyd >/dev/null 2>&1; then
    if systemctl enable --now chronyd >/dev/null 2>&1; then fixed "chronyd keeps the time (enabled and started)"; else todo "could not start chronyd"; fi
  fi
else
  todo "chrony is not installed; once the VM is registered run: dnf install -y chrony && systemctl enable --now chronyd"
fi

# 7. The oslab command, on the VM that holds the labs.
if [ -n "$OSLAB_LINK" ] && [ "$(readlink -f /usr/local/bin/oslab 2>/dev/null)" != "$(readlink -f "$OSLAB_LINK")" ]; then
  if ln -sf "$OSLAB_LINK" /usr/local/bin/oslab 2>/dev/null; then fixed "oslab command installed"; else todo "could not install the oslab command"; fi
fi

# 8. The one-VM lab is remembered for oslab (the same line install.sh --single writes).
if [ "$role" = single ] && ! grep -q '^[^#]*LAB_MODE' "$ETC/oslab.env" 2>/dev/null; then
  printf ': "${LAB_MODE:=single}"  # lab size, set by configure-network.sh\n' >> "$ETC/oslab.env" && fixed "oslab knows this is the one-VM lab"
fi

[ "$changed" -eq 0 ] && printf '  %s: nothing to change\n' "$name"
exit 0
