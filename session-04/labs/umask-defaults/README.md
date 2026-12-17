# Guided exercise: umask-defaults

## Outcomes
- Explain how the umask is subtracted from 666 for files and 777 for directories.
- Create files and directories under a chosen umask.
- Make a umask permanent for one user and for every user.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start umask-defaults
[student@workstation ~]$ ssh servera
```
Setup created the user `dana` (password `redhat123`) and removed any earlier work in `~/umaskdemo`.

## Instructions
1. **Save your current umask in ~/umask.txt**
   The umask is a set of permission bits that are **removed** from the default permissions of every new file (default 666) and directory (default 777).
   Run `umask` as `student` and save its output in `/home/student/umask.txt` (also written `~/umask.txt`). Look at the number: on RHEL a normal user gets `0002` (files 664, directories 775), and root gets `0022`.
   ```
   [student@servera ~]$ umask > ~/umask.txt
   [student@servera ~]$ cat ~/umask.txt
   ```
2. **With umask 027, create the file a.txt and the directory d in ~/umaskdemo**
   Create the folder `~/umaskdemo`. Then, **in the same command line**, set `umask 027` and create the empty file `~/umaskdemo/a.txt` and the directory `~/umaskdemo/d`. Putting the commands in a subshell with parentheses keeps the change from affecting your terminal.
   With umask 027 the file should end up as `-rw-r-----` (640) and the directory as `drwxr-x---` (750).
   ```
   [student@servera ~]$ mkdir ~/umaskdemo
   [student@servera ~]$ (umask 027; touch ~/umaskdemo/a.txt; mkdir ~/umaskdemo/d)
   [student@servera ~]$ ls -ld ~/umaskdemo/a.txt ~/umaskdemo/d
   ```
3. **With umask 077, create the file b.txt in ~/umaskdemo**
   Repeat the idea with a stricter umask. Use a subshell with `umask 077` and create `~/umaskdemo/b.txt`. Only the owner should have access: mode 600.
   A umask of 077 removes every permission for the group and for others.
   ```
   [student@servera ~]$ (umask 077; touch ~/umaskdemo/b.txt)
   [student@servera ~]$ ls -l ~/umaskdemo/b.txt
   ```
4. **Make umask 027 permanent for the user dana**
   A user's own shell start-up file runs at each login. Add the line `umask 027` to `/home/dana/.bashrc`. You are `student`, so write to the file with `sudo` (for example `echo ... | sudo tee -a`).
   This affects only `dana`. The file stays owned by `dana`, because you append to it and do not recreate it.
   ```
   [student@servera ~]$ echo 'umask 027' | sudo tee -a /home/dana/.bashrc
   [student@servera ~]$ sudo tail -n 2 /home/dana/.bashrc
   ```
5. **Make umask 027 the default for every login with a file in /etc/profile.d**
   Files ending in `.sh` in `/etc/profile.d/` are read at each login shell of every user. Create `/etc/profile.d/lab-umask.sh` containing the single line `umask 027`.
   This is the place for a **system-wide** default. It is better than editing `/etc/profile`, which a package update may replace.
   ```
   [student@servera ~]$ echo 'umask 027' | sudo tee /etc/profile.d/lab-umask.sh
   [student@servera ~]$ cat /etc/profile.d/lab-umask.sh
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade umask-defaults
[student@workstation ~]$ oslab finish umask-defaults
```
