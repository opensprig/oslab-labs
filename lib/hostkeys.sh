# SSH to the lab machines without stopping at "Are you sure you want to continue connecting (yes/no)?".
# Sourced by prepare-workstation.sh (install.sh runs it). Needs lib/env.sh: lab_ip, LAB_USER, LAB_DOMAIN.
#
# The lab network is private, so each machine is trusted the first time it is seen (the same as accept-new in
# ssh). A machine seen before is never changed here: if its key later differs, ssh still warns, which is what
# happens after a VM is reinstalled and which `oslab doctor` handles.

LAB_SSH_MARK="# opensprig lab machines"

# lab_ssh_addr NAME : the address NAME answers at. In the one-VM lab (LAB_MODE=single) workstation and serverb are
# other names for servera, so all three are servera's address.
lab_ssh_addr() {
  if [ "${LAB_MODE:-three}" = single ]; then lab_ip "${LAB_SINGLE_HOST:-servera}"; else lab_ip "$1"; fi
}

# lab_ssh_patterns : every way a lab machine is reached: short name, full name and address.
lab_ssh_patterns() {
  local h
  for h in ${LAB_HOSTS:-workstation servera serverb}; do
    printf '%s\n' "$h" "$h.$LAB_DOMAIN" "$(lab_ssh_addr "$h")"
  done | awk 'NF && !seen[$0]++' | tr '\n' ' '
}

# lab_ssh_config_block : the lines added to ~/.ssh/config.
lab_ssh_config_block() {
  printf '%s\nHost %s\n    User %s\n    StrictHostKeyChecking accept-new\n' "$LAB_SSH_MARK" "$(lab_ssh_patterns)" "$LAB_USER"
}

# add_lab_ssh_config : append that block to ~/.ssh/config once, whatever else the file already holds.
add_lab_ssh_config() {
  local cfg="$HOME/.ssh/config"
  grep -qF "$LAB_SSH_MARK" "$cfg" 2>/dev/null && return 0
  { [ -s "$cfg" ] && echo; lab_ssh_config_block; } >> "$cfg"
  chmod 600 "$cfg"
}

# learn_lab_host_keys : for each lab machine that answers now and is not in known_hosts yet, remember its key
# under its short name, full name and address (one-VM lab: one key, stored under all three machines' names). Machines that are not up yet are skipped: the first ssh to
# them (doctor, or a lab step) remembers the key then, without asking.
learn_lab_host_keys() {
  local known="$HOME/.ssh/known_hosts" h ip scan
  local -A names=()
  for h in ${LAB_HOSTS:-workstation servera serverb}; do
    ip="$(lab_ssh_addr "$h")"
    [ -n "$ip" ] || continue
    names[$ip]+="${names[$ip]:+,}$h,$h.$LAB_DOMAIN"
  done
  command -v ssh-keyscan >/dev/null 2>&1 || return 0
  for ip in "${!names[@]}"; do
    ssh-keygen -F "$ip" -f "$known" >/dev/null 2>&1 && continue
    scan="$(ssh-keyscan -T 3 -t ed25519,ecdsa,rsa "$ip" 2>/dev/null | grep -v '^#' || true)"
    [ -n "$scan" ] || continue
    printf '%s\n' "$scan" | awk -v n="${names[$ip]},$ip" '{ $1 = n; print }' >> "$known"
    chmod 600 "$known"
    if [ "${LAB_MODE:-three}" = single ]; then echo "  Remembered the SSH fingerprint of this VM ($ip) for ${LAB_HOSTS:-workstation servera serverb}"
    else echo "  Remembered the SSH fingerprint of ${names[$ip]%%,*} ($ip)"; fi
  done
}
