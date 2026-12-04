#!/usr/bin/env bash
# oslab doctor: check the lab (session-00 verify-env.sh), fix what oslab can fix once the person agrees, then check
# again. Sourced by bin/oslab after lib/common.sh (settings, `on`, `single_vm`, `lab_ip`).
#
# What it fixes, and only where it is wrong (session-00-environment/bootstrap/fix-node.sh does the work on each VM):
#   sudo without a password for the lab user, the lab address (on this VM), host names, the three machine names in
#   /etc/hosts, SELinux enforcing, chronyd, the oslab command; from here also SSH key login to servera and serverb
#   (including a host key that changed because a VM was reinstalled). Passwords are asked for only when needed:
#   the lab user's for sudo (or root's when the user cannot use sudo), once per VM.

FIX_NODE="${OSLAB_FIX_NODE:-$ROOT/session-00-environment/bootstrap/fix-node.sh}"
DOCTOR_LOG=""

doctor_todo() { printf '  [ TODO ] %s\n' "$1" | tee -a "$DOCTOR_LOG"; }

# doctor_check RESULTS : run the environment check, recording its lines for the portal; returns its exit code.
doctor_check() {
  local rc
  set +e
  OSLAB_RESULTS="$1" bash "$ROOT/session-00-environment/bootstrap/verify-env.sh"
  rc=$?
  set -e
  return "$rc"
}

# doctor_offer : explain what fixing does and ask; yes is the default.
doctor_offer() {
  local where="this VM, servera and serverb" ans
  single_vm && where="this VM"
  echo
  echo "oslab can fix most of these on $where: sudo without a password, the machine names and"
  echo "lab address, SSH keys, SELinux (enforcing) and time sync. It changes only what is wrong, and may ask"
  echo "for the $LAB_USER password (or root's) once per VM."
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

# key_ok HOST : the lab user logs in to HOST with its SSH key, without a password.
key_ok() { ssh "${SSH_OPTS[@]}" "${LAB_USER}@$1" true >/dev/null 2>&1; }

# reach HOST : make sure SSH key login to HOST works, fixing a changed host key or a missing key; returns 1 (and
# says what to do) when HOST cannot be reached.
reach() {
  local h="$1" err
  if ! getent hosts "$h" >/dev/null 2>&1; then
    doctor_todo "$h: this VM cannot find the name $h (see the TODO lines above)"
    return 1
  fi
  key_ok "$h" && return 0
  err="$(ssh "${SSH_OPTS[@]}" "${LAB_USER}@$h" true 2>&1 >/dev/null || true)"
  case "$err" in
    *"IDENTIFICATION HAS CHANGED"*|*"Host key verification failed"*)
      ssh-keygen -R "$h" >/dev/null 2>&1; ssh-keygen -R "$h.$LAB_DOMAIN" >/dev/null 2>&1; ssh-keygen -R "$(lab_ip "$h")" >/dev/null 2>&1
      printf '  [ FIXED ] %s: its SSH host key changed (was the VM reinstalled?), so the old key was forgotten\n' "$h" | tee -a "$DOCTOR_LOG"
      key_ok "$h" && return 0 ;;
  esac
  if ! ping -c1 -W2 "$h" >/dev/null 2>&1 && ! timeout 5 bash -c "</dev/tcp/$h/22" 2>/dev/null; then
    doctor_todo "$h does not answer at $(lab_ip "$h"). On its console, log in as root and run: bash configure-network.sh $h"
    return 1
  fi
  if [ ! -t 0 ]; then
    doctor_todo "$h: SSH key login does not work; run 'oslab doctor' in a terminal so it can copy your key"
    return 1
  fi
  mkdir -p ~/.ssh && chmod 700 ~/.ssh
  [ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519
  echo "  Copying your SSH key to $h (enter the $LAB_USER password of $h):"
  if ssh-copy-id -o StrictHostKeyChecking=accept-new "${LAB_USER}@$h" >/dev/null 2>&1 && key_ok "$h"; then
    printf '  [ FIXED ] %s: SSH key login works\n' "$h" | tee -a "$DOCTOR_LOG"
    return 0
  fi
  doctor_todo "$h: could not copy your SSH key; check the $LAB_USER password and run: ssh-copy-id $LAB_USER@$h"
  return 1
}

# fix_there HOST : copy fix-node.sh (with the settings filled in) to HOST and run it there as root.
fix_there() {
  local h="$1" tmp v
  tmp="$(ssh "${SSH_OPTS[@]}" "${LAB_USER}@$h" 'mktemp /tmp/oslab-fix.XXXXXX' 2>/dev/null)" || tmp=""
  if [ -z "$tmp" ] || ! { echo '#!/usr/bin/env bash'; for v in "${FIX_VARS[@]}"; do printf '%s=%q\n' "$v" "${!v}"; done; cat "$FIX_NODE"; } |
      ssh "${SSH_OPTS[@]}" "${LAB_USER}@$h" "cat > $tmp"; then
    doctor_todo "$h: could not copy the fix script there"
    return
  fi
  if ssh "${SSH_OPTS[@]}" "${LAB_USER}@$h" 'sudo -n true' >/dev/null 2>&1; then
    ssh "${SSH_OPTS[@]}" "${LAB_USER}@$h" "sudo bash $tmp $h" | tee -a "$DOCTOR_LOG"
  elif [ ! -t 0 ]; then
    doctor_todo "sudo asks for a password on $h: run 'oslab doctor' in a terminal so it can ask you"
  else
    echo "  sudo on $h asks for the $LAB_USER password (once):"
    # With pipefail, a sudo that refuses (wrong password, or the user may not use sudo) makes this fail.
    if ! ssh -t -o ConnectTimeout="$SSH_TIMEOUT" "${LAB_USER}@$h" "sudo bash $tmp $h" | tee -a "$DOCTOR_LOG"; then
      echo "  Enter the root password of $h instead:"
      ssh -t -o ConnectTimeout="$SSH_TIMEOUT" "${LAB_USER}@$h" "su root -c 'bash $tmp $h'" | tee -a "$DOCTOR_LOG" ||
        doctor_todo "could not become root on $h; log in there as root and run configure-network.sh $h"
    fi
  fi
  ssh "${SSH_OPTS[@]}" "${LAB_USER}@$h" "rm -f $tmp" >/dev/null 2>&1 || true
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
