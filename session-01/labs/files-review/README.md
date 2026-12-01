# Lab: files-review (graded)

## Outcomes
- Sort files with wildcards and brace expansion instead of one file at a time.
- Tell apart moving and copying.

**Run on:** `serverb`.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start files-review
[student@workstation ~]$ ssh serverb
[student@serverb ~]$ ls ~/inbox
invoice-2024-12.pdf  invoice-2025-03.pdf  notes-b.txt  photo10.jpg  receipt-02.pdf
invoice-2025-01.pdf  notes-a.txt          notes-c.txt  photo1.jpg   photo2.jpg
invoice-2025-02.pdf  receipt-01.pdf
```

## Instructions
All commands run on serverb.

1. Create the five directories with one command.
   ```
   [student@serverb ~]$ mkdir -p ~/sorted/{invoices,receipts,notes,photos,reports}
   ```
2. **Move** the 2025 invoices. The pattern leaves the 2024 invoice behind.
   ```
   [student@serverb ~]$ mv ~/inbox/invoice-2025-*.pdf ~/sorted/invoices/
   ```
3. **Move** all receipts.
   ```
   [student@serverb ~]$ mv ~/inbox/receipt-*.pdf ~/sorted/receipts/
   ```
4. **Copy** the notes (`?` matches exactly one character).
   ```
   [student@serverb ~]$ cp ~/inbox/notes-?.txt ~/sorted/notes/
   ```
5. **Move** the photos with a single digit. `photo10.jpg` has two digits, so `photo?.jpg` skips it.
   ```
   [student@serverb ~]$ mv ~/inbox/photo?.jpg ~/sorted/photos/
   ```
6. Create the four report files with one `touch`.
   ```
   [student@serverb ~]$ touch ~/sorted/reports/q{1..4}.txt
   ```

Tip: before a risky `mv`, test the pattern with `ls`: `ls ~/inbox/photo?.jpg` shows exactly which files it will touch.

## Verify your work (before grading)
```
[student@serverb ~]$ ls ~/inbox
invoice-2024-12.pdf  notes-a.txt  notes-b.txt  notes-c.txt  photo10.jpg
[student@serverb ~]$ ls -R ~/sorted
/home/student/sorted:
invoices  notes  photos  receipts  reports

/home/student/sorted/invoices:
invoice-2025-01.pdf  invoice-2025-02.pdf  invoice-2025-03.pdf

/home/student/sorted/notes:
notes-a.txt  notes-b.txt  notes-c.txt

/home/student/sorted/photos:
photo1.jpg  photo2.jpg

/home/student/sorted/receipts:
receipt-01.pdf  receipt-02.pdf

/home/student/sorted/reports:
q1.txt  q2.txt  q3.txt  q4.txt
```
Check against this list:
- `~/inbox` still has the 2024 invoice, the three notes and `photo10.jpg`, and nothing else.
- The notes are in **both** places (copied, not moved).
- No 2025 invoice, receipt or one-digit photo is left in `~/inbox`.

## Grade
On workstation: `oslab grade files-review`. Expected: `Result: 12 of 12 checks passed.` Fix any `[ FAIL ]` line and grade again.

## Finish
`oslab finish files-review` (on workstation).
