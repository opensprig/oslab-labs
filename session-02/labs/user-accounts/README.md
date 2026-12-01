# Guided exercise: user-accounts

## Outcomes
- Create, change, lock and delete local user accounts with `useradd`, `usermod` and `userdel`.
- Read the result in `/etc/passwd`.

**Run on:** `servera`. Use `sudo` for the commands.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start user-accounts
[student@workstation ~]$ ssh servera
[student@servera ~]$ id tom ; id temp1
```
Setup created the users `tom` and `temp1`.

## Instructions
1. Create `maria` with UID 3001, the full name `Maria Lopez` and the shell `/bin/bash`.
   ```
   [student@servera ~]$ sudo useradd -u 3001 -c "Maria Lopez" -s /bin/bash maria
   [student@servera ~]$ id maria
   uid=3001(maria) gid=3001(maria) groups=3001(maria)
   [student@servera ~]$ grep maria /etc/passwd
   maria:x:3001:3001:Maria Lopez:/home/maria:/bin/bash
   ```
2. Create a system account that cannot log in. `-r` makes a system account, `nologin` blocks login.
   ```
   [student@servera ~]$ sudo useradd -r -s /sbin/nologin svc-backup
   [student@servera ~]$ id svc-backup
   uid=9xx(svc-backup) gid=9xx(svc-backup) groups=9xx(svc-backup)
   ```
   System accounts get a UID **below 1000** (the exact number depends on your system). The range is in `/etc/login.defs` (`SYS_UID_MIN`, `SYS_UID_MAX`).
3. Change `tom`: new comment and shell.
   ```
   [student@servera ~]$ sudo usermod -c "Tom Baker" -s /bin/sh tom
   [student@servera ~]$ grep tom /etc/passwd
   tom:x:1xxx:1xxx:Tom Baker:/home/tom:/bin/sh
   ```
4. Lock the password of `tom`.
   ```
   [student@servera ~]$ sudo usermod -L tom
   [student@servera ~]$ sudo passwd -S tom
   tom LK 2026-12-01 0 99999 7 -1 (Password locked.)
   ```
   `LK` means locked. `usermod -U tom` unlocks it again.
5. Delete `temp1` **and** its home directory.
   ```
   [student@servera ~]$ sudo userdel -r temp1
   ```
6. Read the seven fields of a `/etc/passwd` line.
   ```
   maria : x : 3001 : 3001 : Maria Lopez : /home/maria : /bin/bash
     1     2     3      4         5              6            7
   ```
   1 login name, 2 password placeholder (the hash is in `/etc/shadow`), 3 UID, 4 primary GID, 5 comment, 6 home directory, 7 login shell.

## Verify your work (before grading)
| Check | Command | Good result |
|---|---|---|
| maria exists with the right data | `getent passwd maria` | `maria:x:3001:3001:Maria Lopez:/home/maria:/bin/bash` |
| maria has a home | `ls -d /home/maria` | the directory is listed |
| svc-backup is a system account | `id -u svc-backup` | a number below 1000 |
| svc-backup cannot log in | `getent passwd svc-backup` | ends with `/sbin/nologin` |
| tom is changed and locked | `getent passwd tom` and `sudo passwd -S tom` | `Tom Baker`, `/bin/sh`, second word `LK` |
| temp1 is gone | `id temp1` and `ls -d /home/temp1` | `no such user` and `No such file or directory` |

Common mistakes: forgetting `-r` on `userdel` (the home directory stays behind), and forgetting `sudo` (you get `Permission denied`).

## Grade
On workstation: `oslab grade user-accounts`. Expected: `Result: 11 of 11 checks passed.`

## Finish
`oslab finish user-accounts` (on workstation).
