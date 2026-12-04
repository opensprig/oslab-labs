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

# on HOST COMMAND...  : run a command on a lab VM as the student user.
on() {
  local host="$1"
  shift
  ssh "${SSH_OPTS[@]}" "${LAB_USER}@${host}" "$@"
}

# on_sudo HOST 'COMMAND STRING' : run a command string on a lab VM as root.
on_sudo() {
  local host="$1"
  shift
  ssh "${SSH_OPTS[@]}" "${LAB_USER}@${host}" "sudo bash -c $(printf '%q' "$*")"
}

# need_hosts HOST... : stop early if a VM cannot be reached over SSH.
need_hosts() {
  local h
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

# check_sudo_on DESCRIPTION HOST 'COMMAND STRING' : same, but the command runs as root.
check_sudo_on() {
  local desc="$1" host="$2" cmd="$3"
  if on_sudo "$host" "$cmd" >/dev/null 2>&1; then
    pass "$desc"
  else
    fail "$desc"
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
