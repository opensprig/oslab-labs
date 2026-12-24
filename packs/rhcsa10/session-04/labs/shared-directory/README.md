# Guided exercise: shared-directory

## Outcomes
- Use the setgid bit on a directory so new files inherit its group.
- Use the sticky bit so users can delete only their own files.
- Give one more user access with an ACL.
- Find files with special permission bits.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start shared-directory
[student@workstation ~]$ ssh servera
```
Setup created the group `dev`, the users `liam` and `noor` (members of `dev`) and the user `guest` (not a member). Every password is `redhat123`.

## Instructions
1. **Create /srv/devshare owned by group dev with mode 2770**
   Create the directory `/srv/devshare`, make `dev` its group and set the mode to `2770`. The leading `2` is the **setgid** bit: every new file and directory inside gets the group of the directory (`dev`) instead of the creator's primary group.
   The listing from `ls -ld /srv/devshare` should show an `s` in the group execute position: `drwxrws---`.
   ```
   [student@servera ~]$ sudo mkdir /srv/devshare
   [student@servera ~]$ sudo chgrp dev /srv/devshare
   [student@servera ~]$ sudo chmod 2770 /srv/devshare
   [student@servera ~]$ ls -ld /srv/devshare
   ```
2. **Create /srv/devshare/drop with setgid and the sticky bit (mode 3770)**
   Inside `/srv/devshare` create the directory `drop` with group `dev` and mode `3770`. The leading `3` adds the setgid bit (2) and the **sticky bit** (1).
   With the sticky bit, anyone in the group can create files in `drop`, but only a file's owner (or root) can delete or rename it. `ls -ld` shows a `T` at the end: `drwxrws--T`. You are not in the group `dev`, so run `ls` with `sudo` to look inside `/srv/devshare`.
   ```
   [student@servera ~]$ sudo mkdir /srv/devshare/drop
   [student@servera ~]$ sudo chgrp dev /srv/devshare/drop
   [student@servera ~]$ sudo chmod 3770 /srv/devshare/drop
   [student@servera ~]$ sudo ls -ld /srv/devshare/drop
   ```
3. **Give guest read-only access to /srv/devshare with an ACL**
   The mode `2770` gives nothing to users outside the group, and `guest` is not in `dev`. Instead of adding `guest` to the group, add an **access control list** entry that gives only that user read and enter (`r-x`) on the directory.
   Use `setfacl -m u:guest:rX` and check the result with `getfacl /srv/devshare`.
   ```
   [student@servera ~]$ sudo setfacl -m u:guest:rX /srv/devshare
   [student@servera ~]$ getfacl /srv/devshare
   ```
4. **Save the setuid files in /usr/bin in ~/suid.txt**
   A file with the **setuid** bit runs with the rights of its owner (an `s` where the owner's execute bit is). `passwd` uses it to write `/etc/shadow`.
   Use `find` on `/usr/bin` with the permission test for the setuid bit (`-perm -4000`) and save the list in `/home/student/suid.txt` (also written `~/suid.txt`).
   ```
   [student@servera ~]$ find /usr/bin -perm -4000 > ~/suid.txt
   [student@servera ~]$ cat ~/suid.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade shared-directory
[student@workstation ~]$ oslab finish shared-directory
```
