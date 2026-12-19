# Guided exercise: rpm-query

## Outcomes
- Find the package that owns a file.
- List the configuration files of a package.
- Verify an installed package and read the result.
- Inspect and check an RPM file without installing it.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start rpm-query
[student@workstation ~]$ ssh servera
```
Setup installed `dnf-plugins-core`, downloaded the package file `tree` to `~/rpms`, and added a harmless comment line to `/etc/logrotate.conf` so that a package check has something to report. Servera must be registered and able to reach its repositories.

## Instructions
1. **Find the package that owns /usr/bin/passwd and save it in ~/pkg-owner.txt**
   Every installed file belongs to a package, and `rpm -qf` (query file) tells you which one. Run it for `/usr/bin/passwd` and save the answer in `/home/student/pkg-owner.txt` (also written `~/pkg-owner.txt`).
   The answer is a package name with a version, for example `shadow-utils-4.15.0-...`. The file must name the package that owns the file (on RHEL 10 it is shadow-utils, not a package called passwd).
   ```
   [student@servera ~]$ rpm -qf /usr/bin/passwd > ~/pkg-owner.txt
   [student@servera ~]$ cat ~/pkg-owner.txt
   ```
2. **List the configuration files of openssh-server in ~/sshd-files.txt**
   Packages mark some files as configuration files, which an update keeps when you changed them. `rpm -qc PACKAGE` lists them.
   Save the list for `openssh-server` in `/home/student/sshd-files.txt` (also written `~/sshd-files.txt`). It should include `/etc/ssh/sshd_config`.
   ```
   [student@servera ~]$ rpm -qc openssh-server > ~/sshd-files.txt
   [student@servera ~]$ cat ~/sshd-files.txt
   ```
3. **Save the version of the installed bash package in ~/bash-version.txt**
   `rpm -q bash` prints the full package name. To print only the version, add a query format: `rpm -q --qf '%{VERSION}\n' bash`.
   Save **just the version number** in `/home/student/bash-version.txt` (also written `~/bash-version.txt`).
   ```
   [student@servera ~]$ rpm -q --qf '%{VERSION}\n' bash > ~/bash-version.txt
   [student@servera ~]$ cat ~/bash-version.txt
   ```
4. **Verify the logrotate package and save the output in ~/verify.txt**
   `rpm -V PACKAGE` compares the installed files with the package database and prints one line for each file that differs. The first characters show what changed: `S` size, `5` checksum, `T` time. A `c` marks a configuration file.
   Setup edited `/etc/logrotate.conf`. Run `rpm -V logrotate` (use `sudo`, to read every file) and save the output in `/home/student/verify.txt` (also written `~/verify.txt`). It must list `/etc/logrotate.conf`.
   ```
   [student@servera ~]$ sudo rpm -V logrotate | tee ~/verify.txt
   ```
5. **Remove the lab edit from /etc/logrotate.conf**
   Undo the change that `rpm -V` found: delete the comment line `# lab edit` from `/etc/logrotate.conf`. Use `sudo vim` or `sudo sed -i '/# lab edit/d'`.
   Run `sudo rpm -V logrotate` again. The checksum and size flags should be gone (the time flag may remain, because the file's modification time changed).
   ```
   [student@servera ~]$ sudo sed -i '/# lab edit/d' /etc/logrotate.conf
   [student@servera ~]$ sudo rpm -V logrotate
   ```
6. **List the files inside the tree package file in ~/tree-files.txt**
   You can query an RPM file that is **not installed**: add `-p` and give the file name. List its files with `-l`.
   Go to `~/rpms`, find the file `tree-....rpm`, and save the output of `rpm -qlp` in `/home/student/tree-files.txt` (also written `~/tree-files.txt`). It should list `/usr/bin/tree`.
   ```
   [student@servera ~]$ ls ~/rpms
   [student@servera ~]$ rpm -qlp ~/rpms/tree-*.rpm > ~/tree-files.txt
   [student@servera ~]$ cat ~/tree-files.txt
   ```
7. **Check the signature of the tree package file in ~/tree-check.txt**
   Before you install a downloaded package, check that it is intact and signed by a key you trust. `rpm -K FILE.rpm` (check signature) does that and prints `OK` when the digests and signatures are good.
   Save the output for the file in `~/rpms` in `/home/student/tree-check.txt` (also written `~/tree-check.txt`).
   ```
   [student@servera ~]$ rpm -K ~/rpms/tree-*.rpm > ~/tree-check.txt
   [student@servera ~]$ cat ~/tree-check.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade rpm-query
[student@workstation ~]$ oslab finish rpm-query
```
