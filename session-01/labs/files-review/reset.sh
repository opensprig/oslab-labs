#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts serverb
on serverb 'rm -rf ~/inbox ~/sorted'
info "Lab files-review cleaned up."
