#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on servera 'rm -rf ~/docs ~/backup && mkdir ~/docs && printf "Quarterly report v1\n" > ~/docs/report.txt'
info "Lab files-links is ready. Log in with: ssh ${LAB_USER}@servera"
