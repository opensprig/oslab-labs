#!/usr/bin/env bash
# Walkthrough for files-review. Run on serverb as student.
set -euo pipefail
cd ~

mkdir -p ~/sorted/{invoices,receipts,notes,photos,reports}   # 1
mv ~/inbox/invoice-2025-*.pdf ~/sorted/invoices/             # 2 the glob skips the 2024 invoice
mv ~/inbox/receipt-*.pdf ~/sorted/receipts/                  # 3
cp ~/inbox/notes-?.txt ~/sorted/notes/                       # 4 ? matches exactly one character
mv ~/inbox/photo?.jpg ~/sorted/photos/                       # 5 photo10.jpg has two digits, so it stays
touch ~/sorted/reports/q{1..4}.txt                           # 6
