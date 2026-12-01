#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts serverb
on serverb 'rm -rf ~/inbox ~/sorted && mkdir ~/inbox && cd ~/inbox && touch invoice-2024-12.pdf invoice-2025-0{1,2,3}.pdf receipt-0{1,2}.pdf notes-{a,b,c}.txt photo{1,2,10}.jpg'
info "Lab files-review is ready. Log in with: ssh ${LAB_USER}@serverb"
