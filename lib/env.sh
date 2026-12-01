#!/usr/bin/env bash
# Load the OpenSprig lab settings. Source this file; do not run it.
# Priority: environment/command line > ~/.oslab.env > /etc/oslab.env > lab.env in the repository.
# User override files are read first; lab.env then only fills in what is still unset.
_oslab_env_root="${OSLAB_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
for _f in "${OSLAB_ENV:-}" "${HOME:-/root}/.oslab.env" /etc/oslab.env "$_oslab_env_root/lab.env"; do
  # shellcheck disable=SC1090
  [ -n "$_f" ] && [ -f "$_f" ] && . "$_f"
done
unset _f _oslab_env_root

# lab_ip NAME : address of workstation, servera or serverb.
lab_ip() {
  case "$1" in
    workstation) echo "$WORKSTATION_IP" ;;
    servera)     echo "$SERVERA_IP" ;;
    serverb)     echo "$SERVERB_IP" ;;
    *) return 1 ;;
  esac
}

# os_ok ID VERSION_ID : succeed when the OS ID and major version are allowed by the settings.
os_ok() {
  local id="$1" major="${2%%.*}" w
  [ "$SUPPORTED_RHEL" = any ] && return 0
  case " $LAB_OS_IDS " in *" $id "*) ;; *) return 1 ;; esac
  for w in $SUPPORTED_RHEL; do [ "$w" = "$major" ] && return 0; done
  return 1
}
