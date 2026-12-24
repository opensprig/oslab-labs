# Guided exercise: journal-maintenance

## Outcomes
- Read the journal disk usage and the list of boots.
- Reduce the journal with `--vacuum-size`.
- Give a user permission to read the journal by group membership.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start journal-maintenance
[student@workstation ~]$ ssh servera
```
Setup removed earlier lab files and removed `student` from the group `systemd-journal` if it was a member.

## Instructions
1. **Save the disk space used by the journal in ~/disk-usage.txt**
   `journalctl --disk-usage` prints how much space the archived and active journal files use. Save its output in `/home/student/disk-usage.txt` (also written `~/disk-usage.txt`). You need `sudo` to count all files.
   ```
   [student@servera ~]$ sudo journalctl --disk-usage > ~/disk-usage.txt
   [student@servera ~]$ cat ~/disk-usage.txt
   ```
2. **Save the list of boots in ~/boots.txt**
   The journal can keep messages of several boots (if it is stored on disk). `journalctl --list-boots` lists them with an index (`0` is the current boot, `-1` the one before) and their time range.
   Save the list in `/home/student/boots.txt` (also written `~/boots.txt`). With a volatile journal there may be only one line.
   ```
   [student@servera ~]$ sudo journalctl --list-boots --no-pager > ~/boots.txt
   [student@servera ~]$ cat ~/boots.txt
   ```
3. **Shrink the archived journal to 100 MB and save the result in ~/vacuum.txt**
   To free space you can delete old archived journal files: `journalctl --vacuum-size=100M` keeps at most 100 MB of archives. (`--vacuum-time=2weeks` deletes by age instead.) Both only remove **archived** files, not the active journal.
   Run the command with `sudo` and save its output in `/home/student/vacuum.txt` (also written `~/vacuum.txt`). It prints how much it freed, even if that was nothing.
   ```
   [student@servera ~]$ sudo journalctl --vacuum-size=100M 2>&1 | tee ~/vacuum.txt
   ```
4. **Let student read the whole journal without sudo**
   Only root and members of the groups `systemd-journal`, `adm` and `wheel` can read the full journal. Add `student` to `systemd-journal` as a **supplementary** group, with the option that appends (`-aG`).
   The new group applies from the next login, so log out and in again, or run `newgrp systemd-journal`, before you try `journalctl` without `sudo`.
   ```
   [student@servera ~]$ sudo usermod -aG systemd-journal student
   [student@servera ~]$ id student
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade journal-maintenance
[student@workstation ~]$ oslab finish journal-maintenance
```
