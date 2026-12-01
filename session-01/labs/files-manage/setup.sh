#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on servera 'rm -rf ~/media && printf "temporary notes\n" > ~/obsolete-notes.txt'
info "Lab files-manage is ready. Log in with: ssh ${LAB_USER}@servera"
