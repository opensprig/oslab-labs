#!/usr/bin/env bash
# Shared helpers for OpenSprig RHCSA labs.
# Source this file from a lab script. Do not run it directly.

. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
SSH_OPTS=(-o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout="${SSH_TIMEOUT}")

PASS=0
FAIL=0

info() { printf '%s\n' "$*"; }
# task ID... : the step(s) of the lab's page that the checks after this line belong to (portal step ids). The page
# shows each check under its step and ticks a step once all of its checks pass. `task` alone: no step.
OSLAB_TASK=""
task() { OSLAB_TASK="$*"; }

# _record RESULT TEXT : keep a check result (and its step) for oslab, which sends it to the learning portal when linked.
_record() {
  if [ -n "${OSLAB_RESULTS:-}" ]; then printf '%s\t%s\t%s\n' "$1" "$2" "$OSLAB_TASK" >> "$OSLAB_RESULTS" 2>/dev/null || true; fi
}
die()  { printf 'ERROR: %s\n' "$*" >&2; _record ERROR "$*"; exit 2; }

# single_vm : true in the one-VM lab (LAB_MODE=single), where workstation, servera and serverb are all this VM.
single_vm() { [ "${LAB_MODE:-three}" = single ]; }

# on HOST COMMAND...  : run a command on a lab VM as the student user. In the one-VM lab it runs here, from the
# home folder like an SSH login, instead of over SSH.
on() {
  local host="$1"
  shift
  if single_vm; then
    local IFS=' '
    ( cd ~ && bash -c "$*" )
    return
  fi
  ssh "${SSH_OPTS[@]}" "${LAB_USER}@${host}" "$@"
}

# on_sudo HOST 'COMMAND STRING' : run a command string on a lab VM as root.
on_sudo() {
  local host="$1"
  shift
  if single_vm; then
    local IFS=' '
    ( cd ~ && sudo -n bash -c "$*" )
    return
  fi
  ssh "${SSH_OPTS[@]}" "${LAB_USER}@${host}" "sudo bash -c $(printf '%q' "$*")"
}

# lab_part DISK N : the name of partition N of DISK (/dev/sdb -> /dev/sdb1, /dev/nvme0n2 -> /dev/nvme0n2p1).
lab_part() {
  case "$1" in
    *[0-9]) printf '%sp%s\n' "$1" "$2" ;;
    *) printf '%s%s\n' "$1" "$2" ;;
  esac
}

# need_hosts HOST... : stop early if a VM cannot be reached over SSH. In the one-VM lab: stop early unless
# oslab runs as the lab user with sudo, as it would over SSH.
need_hosts() {
  local h
  if single_vm; then
    [ "$(id -un)" = "$LAB_USER" ] || die "Run oslab as ${LAB_USER} on this VM (one-VM lab), not as $(id -un)."
    sudo -n true 2>/dev/null || die "${LAB_USER} needs sudo without a password on this VM. See Session 0, step 5."
    return 0
  fi
  for h in "$@"; do
    if ! on "$h" true >/dev/null 2>&1; then
      die "Cannot log in to ${h} as ${LAB_USER}. Is the VM running, and did you run prepare-workstation.sh?"
    fi
  done
}

pass() { printf '  [ PASS ] %s\n' "$1"; PASS=$((PASS + 1)); _record PASS "$1"; }
fail() { printf '  [ FAIL ] %s\n' "$1"; FAIL=$((FAIL + 1)); _record FAIL "$1"; }

# check DESCRIPTION COMMAND... : run a command on this VM; PASS when it exits 0.
check() {
  local desc="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    pass "$desc"
  else
    fail "$desc"
  fi
}

# check_on DESCRIPTION HOST 'COMMAND STRING' : PASS when the command exits 0.
check_on() {
  local desc="$1" host="$2" cmd="$3"
  if on "$host" "$cmd" >/dev/null 2>&1; then
    pass "$desc"
  else
    fail "$desc"
  fi
}

# sudo_ok HOST : sudo works without a password on HOST as the lab user (checked once per run).
declare -A _OSLAB_SUDO=()
sudo_ok() {
  local h="$1"
  if [ -z "${_OSLAB_SUDO[$h]:-}" ]; then
    if on "$h" 'sudo -n true' >/dev/null 2>&1; then _OSLAB_SUDO[$h]=yes; else _OSLAB_SUDO[$h]=no; fi
  fi
  [ "${_OSLAB_SUDO[$h]}" = yes ]
}

# check_sudo_on DESCRIPTION HOST 'COMMAND STRING' : same, but the command runs as root. When it fails because sudo
# asks for a password (oslab and `oslab connect` run without a terminal), the result says so.
check_sudo_on() {
  local desc="$1" host="$2" cmd="$3"
  if on_sudo "$host" "$cmd" >/dev/null 2>&1; then
    pass "$desc"
  elif sudo_ok "$host"; then
    fail "$desc"
  else
    fail "$desc (sudo on $host asks for a password)"
    if [ "${_OSLAB_SUDO_TOLD:-}" != yes ]; then
      _OSLAB_SUDO_TOLD=yes
      printf '         sudo needs a password on %s, so oslab cannot check this. The kickstart gives %s passwordless sudo;\n' "$host" "$LAB_USER"
      printf '         on a VM installed by hand, run there:  echo "%s ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/%s\n' "$LAB_USER" "$LAB_USER"
    fi
  fi
}

# summary : print the result and exit 0 only when every check passed.
summary() {
  local total=$((PASS + FAIL))
  echo
  if [ "$FAIL" -eq 0 ]; then
    printf 'Result: %d of %d checks passed. Well done!\n' "$PASS" "$total"
    exit 0
  fi
  printf 'Result: %d of %d checks passed. Fix the failed items and grade again.\n' "$PASS" "$total"
  exit 1
}
