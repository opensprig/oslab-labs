# Lab: files-review (graded)

**Goal:** sort a messy inbox using shell expansions, not one file at a time.

**Run on:** `serverb`.

## Prepare
On workstation: `oslab start files-review`
This fills `~/inbox` on serverb with documents and photos.

## Tasks
Work in the student home directory on serverb. Use wildcards (`*`, `?`, `[ ]`) or brace expansion wherever it makes sense.

1. Create the directories `~/sorted/invoices`, `~/sorted/receipts`, `~/sorted/notes`, `~/sorted/photos` and `~/sorted/reports`.
2. **Move** every 2025 invoice (`invoice-2025-*.pdf`) from `~/inbox` to `~/sorted/invoices`. Leave the 2024 invoice where it is.
3. **Move** all receipts (`receipt-*.pdf`) to `~/sorted/receipts`.
4. **Copy** (do not move) all notes (`notes-?.txt`) to `~/sorted/notes`.
5. **Move** the photos whose name has exactly one digit (`photo1.jpg`, `photo2.jpg`) to `~/sorted/photos`. `photo10.jpg` stays in the inbox.
6. Create the empty files `q1.txt`, `q2.txt`, `q3.txt` and `q4.txt` in `~/sorted/reports` with a single `touch` command.

## Grade and clean up
On workstation: `oslab grade files-review`
When you are done: `oslab finish files-review`
