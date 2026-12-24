#!/usr/bin/env bash
# Load the OpenSprig lab settings. Source this file; do not run it.
# Priority: environment/command line > ~/.oslab.env > /etc/oslab.env > lab.env in the repository.
# User override files are read first; lab.env then only fills in what is still unset.
_oslab_env_root="${OSLAB_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
# The course's lab pack (OSLAB_PACK, else the one chosen at install, else rhcsa10). Its pack.env (machine names and
# addresses) is read after the user's files and before lab.env, so a user override still wins.
if [ -z "${OSLAB_PACK:-}" ] && [ -f "${OSLAB_CONFIG_DIR:-${HOME:-/root}/.config/oslab}/pack" ]; then
  OSLAB_PACK="$(tr -dc 'a-z0-9-' < "${OSLAB_CONFIG_DIR:-${HOME:-/root}/.config/oslab}/pack")"
fi
case "${OSLAB_PACK:-}" in [a-z]*) ;; *) OSLAB_PACK=rhcsa10 ;; esac
export OSLAB_PACK
for _f in "${OSLAB_ENV:-}" "${HOME:-/root}/.oslab.env" /etc/oslab.env "$_oslab_env_root/packs/$OSLAB_PACK/pack.env" "$_oslab_env_root/lab.env"; do
  # shellcheck disable=SC1090
  [ -n "$_f" ] && [ -f "$_f" ] && . "$_f"
done
unset _f _oslab_env_root
# The lab machines (RHCSA: workstation servera serverb), the one that runs oslab, and the VM of the one-VM lab.
: "${LAB_HOSTS:=workstation servera serverb}"
: "${LAB_SINGLE_HOST:=servera}"

# lab_ip NAME : address of a lab machine (workstation, servera, serverb; for RHCE control, node1, node2): the
# setting NAME_IP (upper case).
lab_ip() {
  local v
  case "$1" in [a-z]*) ;; *) return 1 ;; esac
  case " $LAB_HOSTS " in *" $1 "*) ;; *) return 1 ;; esac
  v="$(printf '%s_IP' "$1" | tr 'a-z-' 'A-Z_')"
  [ -n "${!v:-}" ] || return 1
  printf '%s\n' "${!v}"
}

# os_ok ID VERSION_ID : succeed when the OS ID and major version are allowed by the settings.
os_ok() {
  local id="$1" major="${2%%.*}" w
  [ "$SUPPORTED_RHEL" = any ] && return 0
  case " $LAB_OS_IDS " in *" $id "*) ;; *) return 1 ;; esac
  for w in $SUPPORTED_RHEL; do [ "$w" = "$major" ] && return 0; done
  return 1
}
