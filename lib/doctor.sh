#!/usr/bin/env bash
# oslab doctor: check the lab (the pack's session-00-environment/doctor.sh), fix what oslab can fix once the person agrees, then check
# again. Sourced by bin/oslab after lib/common.sh (settings, `on`, `single_vm`, `lab_ip`).
#
# What it fixes, and only where it is wrong (packs/rhcsa10/session-00-environment/bootstrap/fix-node.sh does the work on each VM):
#   sudo without a password for the lab user, the lab address (on this VM; never in the one-VM lab, whose network is
#   not changed), host names, the three machine names in
#   /etc/hosts, SELinux enforcing, chronyd, the oslab command; from here also SSH key login to servera and serverb
#   (including a host key that changed because a VM was reinstalled). Passwords are asked for only when needed:
#   the lab user's for sudo (or root's when the user cannot use sudo), once per VM.

FIX_NODE="${OSLAB_FIX_NODE:-$ROOT/packs/rhcsa10/session-00-environment/bootstrap/fix-node.sh}"
DOCTOR_LOG=""

doctor_todo() { printf '  [ TODO ] %s\n' "$1" | tee -a "$DOCTOR_LOG"; }

# doctor_check RESULTS : run the environment check, recording its lines for the portal; returns its exit code.
# The check is the active lab pack's: packs/<pack>/session-00-environment/doctor.sh (RHCSA's runs verify-env.sh).
doctor_check() {
  local rc script="$ROOT/packs/${OSLAB_PACK:-rhcsa10}/session-00-environment/doctor.sh"
  if [ ! -f "$script" ]; then echo "The lab pack ${OSLAB_PACK:-rhcsa10} has no environment check (session-00-environment/doctor.sh)." >&2; return 2; fi
  set +e
  OSLAB_RESULTS="$1" bash "$script"
  rc=$?
  set -e
  return "$rc"
}

# doctor_can_fix : only the RHCSA pack has fixes so far; other packs say what to do by hand.
doctor_can_fix() { [ "${OSLAB_PACK:-rhcsa10}" = rhcsa10 ]; }

# doctor_offer : explain what fixing does and ask; yes is the default.
doctor_offer() {
  local ans
  echo
  if single_vm; then
    echo "oslab can fix most of these on this VM: sudo without a password, the machine names, SSH keys,"
    echo "SELinux (enforcing) and time sync. The network is not changed. It changes only what is wrong, and"
    echo "may ask for the $LAB_USER password (or root's) once."
  else
    echo "oslab can fix most of these on this VM, servera and serverb: sudo without a password, the machine names"
    echo "and lab address, SSH keys, SELinux (enforcing) and time sync. It changes only what is wrong, and may ask"
    echo "for the $LAB_USER password (or root's) once per VM."
  fi
  echo
  echo "These lines go in /etc/hosts on each VM (any older lines for these names are replaced):"
  hosts_plan
  echo
  read -r -p "Fix them now? [Y/n] " ans || return 1
  case "$ans" in ""|y|Y|yes|Yes|YES) return 0 ;; *) return 1 ;; esac
}

# The settings fix-node.sh needs.
FIX_VARS=(LAB_USER LAB_DOMAIN LAB_PREFIX WORKSTATION_IP SERVERA_IP SERVERB_IP LAB_NIC REQUIRE_SELINUX_ENFORCING)

# fix_here ROLE : run fix-node.sh as root on this VM. sudo asks for the password when it needs one; a user who
# cannot use sudo at all is asked for the root password instead.
fix_here() {
  local role="$1" v envs=()
  for v in "${FIX_VARS[@]}"; do envs+=("$v=${!v}"); done
  envs+=("OSLAB_LOCAL=yes" "OSLAB_LINK=$ROOT/bin/oslab")
  if sudo -n true 2>/dev/null; then
    sudo env "${envs[@]}" bash "$FIX_NODE" "$role" | tee -a "$DOCTOR_LOG"
  elif [ ! -t 0 ]; then
    doctor_todo "sudo asks for a password on this VM: run 'oslab doctor' in a terminal so it can ask you"
  else
    echo "  sudo asks for the $LAB_USER password of this VM (once):"
    if sudo -v 2>/dev/null; then
      sudo env "${envs[@]}" bash "$FIX_NODE" "$role" | tee -a "$DOCTOR_LOG"
    else
      echo "  $LAB_USER cannot use sudo here. Enter the root password of this VM instead:"
      su root -c "$(printf '%q ' env "${envs[@]}" bash "$FIX_NODE" "$role")" | tee -a "$DOCTOR_LOG" ||
        doctor_todo "could not become root on this VM; log in as root and run: bash $FIX_NODE $role"
    fi
  fi
}

# Where to reach a VM when it does not answer at its lab address yet (a VM that only has its automatic address).
# Seeded from OSLAB_SERVERA_ADDR / OSLAB_SERVERB_ADDR, or typed when doctor asks.
declare -A TARGET=()
[ -n "${OSLAB_SERVERA_ADDR:-}" ] && TARGET[servera]="$OSLAB_SERVERA_ADDR"
[ -n "${OSLAB_SERVERB_ADDR:-}" ] && TARGET[serverb]="$OSLAB_SERVERB_ADDR"
# tgt HOST : what ssh connects to for HOST: the name, or the address given for it.
tgt() { printf '%s' "${TARGET[$1]:-$1}"; }

# hosts_plan : the /etc/hosts lines doctor puts on each VM, so the person sees them before agreeing.
hosts_plan() {
  if single_vm; then
    printf '  %-15s %s\n' "$SERVERA_IP" "servera.$LAB_DOMAIN servera" "$SERVERA_IP" "workstation.$LAB_DOMAIN workstation" "$SERVERA_IP" "serverb.$LAB_DOMAIN serverb"
  else
    printf '  %-15s %s\n' "$WORKSTATION_IP" "workstation.$LAB_DOMAIN workstation" "$SERVERA_IP" "servera.$LAB_DOMAIN servera" "$SERVERB_IP" "serverb.$LAB_DOMAIN serverb"
  fi
}

# key_ok HOST : the lab user logs in to HOST with its SSH key, without a password.
key_ok() { ssh "${SSH_OPTS[@]}" "${LAB_USER}@$(tgt "$1")" true >/dev/null 2>&1; }

# ask_address HOST : HOST does not answer at its lab address. Ask for the address it has now (for example the
# automatic NAT address, see `ip -4 addr` on its console); doctor then adds the lab address there. Returns 0 when
# HOST answers SSH at the address typed.
ask_address() {
  local h="$1" a
  [ -t 0 ] || return 1
  echo "  $h does not answer at its lab address $(lab_ip "$h")."
  read -r -p "  Its address now (see 'ip -4 addr' on its console), or Enter to skip: " a || return 1
  [ -n "$a" ] || return 1
  case "$a" in *[!0-9.]*|"") echo "  That is not an IPv4 address."; return 1 ;; esac
  if timeout 5 bash -c "</dev/tcp/$a/22" 2>/dev/null; then TARGET[$h]="$a"; return 0; fi
  echo "  Nothing answers SSH at $a."
  return 1
}

# reach HOST : make sure SSH key login to HOST works, fixing a changed host key or a missing key; returns 1 (and
# says what to do) when HOST cannot be reached.
reach() {
  local h="$1" err t
  if ! getent hosts "$h" >/dev/null 2>&1 && [ -z "${TARGET[$h]:-}" ]; then
    doctor_todo "$h: this VM cannot find the name $h (see the TODO lines above)"
    return 1
  fi
  if [ -z "${TARGET[$h]:-}" ] && ! ping -c1 -W2 "$h" >/dev/null 2>&1 && ! timeout 5 bash -c "</dev/tcp/$h/22" 2>/dev/null; then
    ask_address "$h" || true
  fi
  t="$(tgt "$h")"
  key_ok "$h" && return 0
  err="$(ssh "${SSH_OPTS[@]}" "${LAB_USER}@$t" true 2>&1 >/dev/null || true)"
  case "$err" in
    *"IDENTIFICATION HAS CHANGED"*|*"Host key verification failed"*)
      ssh-keygen -R "$h" >/dev/null 2>&1; ssh-keygen -R "$h.$LAB_DOMAIN" >/dev/null 2>&1; ssh-keygen -R "$(lab_ip "$h")" >/dev/null 2>&1
      [ "$t" = "$h" ] || ssh-keygen -R "$t" >/dev/null 2>&1
      printf '  [ FIXED ] %s: its SSH host key changed (was the VM reinstalled?), so the old key was forgotten\n' "$h" | tee -a "$DOCTOR_LOG"
      key_ok "$h" && return 0 ;;
  esac
  if ! ping -c1 -W2 "$t" >/dev/null 2>&1 && ! timeout 5 bash -c "</dev/tcp/$t/22" 2>/dev/null; then
    if single_vm; then doctor_todo "this VM does not answer SSH at $t: run  sudo systemctl enable --now sshd"
    else doctor_todo "$h does not answer at $t. On its console, log in as root and run: bash configure-network.sh $h"; fi
    return 1
  fi
  if [ ! -t 0 ]; then
    doctor_todo "$h: SSH key login does not work; run 'oslab doctor' in a terminal so it can copy your key"
    return 1
  fi
  mkdir -p ~/.ssh && chmod 700 ~/.ssh
  [ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519
  echo "  Copying your SSH key to $h (enter the $LAB_USER password of $h):"
  if ssh-copy-id -o StrictHostKeyChecking=accept-new "${LAB_USER}@$t" >/dev/null 2>&1 && key_ok "$h"; then
    printf '  [ FIXED ] %s: SSH key login works\n' "$h" | tee -a "$DOCTOR_LOG"
    return 0
  fi
  doctor_todo "$h: could not copy your SSH key; check the $LAB_USER password and run: ssh-copy-id $LAB_USER@$t"
  return 1
}

# fix_there HOST : copy fix-node.sh (with the settings filled in) to HOST and run it there as root.
fix_there() {
  local h="$1" tmp v t
  t="$(tgt "$h")"
  tmp="$(ssh "${SSH_OPTS[@]}" "${LAB_USER}@$t" 'mktemp /tmp/oslab-fix.XXXXXX' 2>/dev/null)" || tmp=""
  if [ -z "$tmp" ] || ! { echo '#!/usr/bin/env bash'; for v in "${FIX_VARS[@]}"; do printf '%s=%q\n' "$v" "${!v}"; done
      # Reached by another address: this session stays on it, so the lab address can be added.
      [ "$t" = "$h" ] || echo 'OSLAB_LOCAL=yes'
      cat "$FIX_NODE"; } | ssh "${SSH_OPTS[@]}" "${LAB_USER}@$t" "cat > $tmp"; then
    doctor_todo "$h: could not copy the fix script there"
    return
  fi
  if ssh "${SSH_OPTS[@]}" "${LAB_USER}@$t" 'sudo -n true' >/dev/null 2>&1; then
    ssh "${SSH_OPTS[@]}" "${LAB_USER}@$t" "sudo bash $tmp $h" | tee -a "$DOCTOR_LOG"
  elif [ ! -t 0 ]; then
    doctor_todo "sudo asks for a password on $h: run 'oslab doctor' in a terminal so it can ask you"
  else
    echo "  sudo on $h asks for the $LAB_USER password (once):"
    # With pipefail, a sudo that refuses (wrong password, or the user may not use sudo) makes this fail.
    if ! ssh -t -o ConnectTimeout="$SSH_TIMEOUT" "${LAB_USER}@$t" "sudo bash $tmp $h" | tee -a "$DOCTOR_LOG"; then
      echo "  Enter the root password of $h instead:"
      ssh -t -o ConnectTimeout="$SSH_TIMEOUT" "${LAB_USER}@$t" "su root -c 'bash $tmp $h'" | tee -a "$DOCTOR_LOG" ||
        doctor_todo "could not become root on $h; log in there as root and run configure-network.sh $h"
    fi
  fi
  ssh "${SSH_OPTS[@]}" "${LAB_USER}@$t" "rm -f $tmp" >/dev/null 2>&1 || true
}

# doctor_fix : fix this VM, then (three-VM lab) servera and serverb.
doctor_fix() {
  set +e
  DOCTOR_LOG="$(mktemp "${TMPDIR:-/tmp}/oslab-doctor-fix.XXXXXX")"
  # SSH keys and logins belong to the lab user, so fixing runs as that user (it uses sudo for the rest).
  if [ "$(id -un)" != "$LAB_USER" ] && [ -z "${OSLAB_DOCTOR_ANY_USER:-}" ]; then
    doctor_todo "run 'oslab doctor' as $LAB_USER, not as $(id -un): it fixes things with sudo and copies $LAB_USER's SSH key"
    set -e
    return
  fi
  if single_vm; then
    echo "This VM (one-VM lab: servera)"
    fix_here single
    # So `ssh servera` in a lab step works without a password here too.
    key_ok servera || reach servera >/dev/null || true
  else
    echo "This VM (workstation)"
    fix_here workstation
    local h
    for h in servera serverb; do
      echo "$h"
      reach "$h" && fix_there "$h"
    done
  fi
  set -e
}

# doctor_todo_report : after checking again, repeat what still needs a person.
doctor_todo_report() {
  [ -n "$DOCTOR_LOG" ] && [ -f "$DOCTOR_LOG" ] || return 0
  if grep -q '\[ TODO \]' "$DOCTOR_LOG"; then
    echo
    echo "Still to do by hand:"
    grep '\[ TODO \]' "$DOCTOR_LOG" | sed 's/^  \[ TODO \] /  - /' | sort -u
  fi
  rm -f "$DOCTOR_LOG"
}
