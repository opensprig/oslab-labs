#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts serverb
info "Grading files-review on serverb"

task dirs
for dir in invoices receipts notes photos reports; do
  check_on "Directory ~/sorted/$dir exists" serverb "test -d ~/sorted/$dir"
done
task invoices
check_on "2025 invoices moved to ~/sorted/invoices" serverb \
  'test -f ~/sorted/invoices/invoice-2025-01.pdf && test -f ~/sorted/invoices/invoice-2025-02.pdf && test -f ~/sorted/invoices/invoice-2025-03.pdf && ! ls ~/inbox/invoice-2025-* >/dev/null 2>&1'
check_on "2024 invoice left in ~/inbox" serverb \
  'test -f ~/inbox/invoice-2024-12.pdf && test ! -e ~/sorted/invoices/invoice-2024-12.pdf'
task receipts
check_on "Receipts moved to ~/sorted/receipts" serverb \
  'test -f ~/sorted/receipts/receipt-01.pdf && test -f ~/sorted/receipts/receipt-02.pdf && ! ls ~/inbox/receipt-* >/dev/null 2>&1'
task notes
check_on "Notes copied to ~/sorted/notes and still in ~/inbox" serverb \
  'for l in a b c; do test -f ~/sorted/notes/notes-$l.txt && test -f ~/inbox/notes-$l.txt || exit 1; done'
task photos
check_on "Single-digit photos moved to ~/sorted/photos" serverb \
  'test -f ~/sorted/photos/photo1.jpg && test -f ~/sorted/photos/photo2.jpg && test ! -e ~/inbox/photo1.jpg && test ! -e ~/inbox/photo2.jpg'
check_on "photo10.jpg still in ~/inbox" serverb \
  'test -f ~/inbox/photo10.jpg && test ! -e ~/sorted/photos/photo10.jpg'
task reports
check_on "Report files q1.txt to q4.txt exist" serverb \
  'for n in 1 2 3 4; do test -f ~/sorted/reports/q$n.txt || exit 1; done'

summary
