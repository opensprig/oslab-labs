# Guided exercise: selinux-modes

## Outcomes
- Read the mode with `getenforce` and `sestatus`.
- Change the running mode with `setenforce`.
- Explain the config file `/etc/selinux/config`.
- Show the SELinux label of a user and of processes.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start selinux-modes
[student@workstation ~]$ ssh servera
```
Setup made sure SELinux is **enforcing** now and in `/etc/selinux/config`. Finish the lab with SELinux enforcing again.

## Instructions
1. **Save the output of sestatus in ~/sestatus.txt**
   `sestatus` shows if SELinux is enabled, the **current mode** (enforcing or permissive), the mode from the config file and the loaded policy name.
   Save the output in `/home/student/sestatus.txt` (also written `~/sestatus.txt`). Compare the lines `Current mode` and `Mode from config file`.
   ```
   [student@servera ~]$ sestatus > ~/sestatus.txt
   [student@servera ~]$ cat ~/sestatus.txt
   ```
2. **Switch to permissive mode, save getenforce in ~/mode-permissive.txt, then switch back to enforcing**
   In **permissive** mode SELinux still logs what it would deny but blocks nothing. It is useful to find out whether SELinux causes a problem. `sudo setenforce 0` selects permissive for the running system and `sudo setenforce 1` selects enforcing. These do not survive a reboot.
   Do this in order: (1) `sudo setenforce 0`; (2) save the output of `getenforce` in `/home/student/mode-permissive.txt` (also written `~/mode-permissive.txt`); (3) `sudo setenforce 1`. The file must say `Permissive` and the system must be `Enforcing` at the end.
   ```
   [student@servera ~]$ sudo setenforce 0
   [student@servera ~]$ getenforce | tee ~/mode-permissive.txt
   [student@servera ~]$ sudo setenforce 1
   [student@servera ~]$ getenforce
   ```
3. **Make sure the permanent mode in /etc/selinux/config is enforcing**
   The file `/etc/selinux/config` holds the mode used at **boot**: the line `SELINUX=enforcing`, `permissive` or `disabled`. A change here applies after the next reboot. (Setting `disabled` is not recommended: it needs a full relabel to turn SELinux on again.)
   Look at the line with `grep ^SELINUX= /etc/selinux/config`. It should say `enforcing`. If it does not, correct it with `sudo vim`.
   ```
   [student@servera ~]$ grep '^SELINUX=' /etc/selinux/config
   [student@servera ~]$ sudo sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
   ```
4. **Save the SELinux context of your own user in ~/user-label.txt**
   Every user and process has a security context: `user:role:type:level`, for example `unconfined_u:unconfined_r:unconfined_t:s0`. The third part is the **type**, which is what the policy rules use. `id -Z` prints the context of your shell.
   Save it in `/home/student/user-label.txt` (also written `~/user-label.txt`).
   ```
   [student@servera ~]$ id -Z > ~/user-label.txt
   [student@servera ~]$ cat ~/user-label.txt
   ```
5. **Save the context of the sshd process in ~/sshd-label.txt**
   The `-Z` option of `ps` adds the context to the output of a process. A daemon runs in its own type, here `sshd_t`, so the policy can limit what it may do.
   Save the lines for `sshd` from `ps -eZ` in `/home/student/sshd-label.txt` (also written `~/sshd-label.txt`).
   ```
   [student@servera ~]$ ps -eZ | grep '[s]shd' > ~/sshd-label.txt
   [student@servera ~]$ cat ~/sshd-label.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade selinux-modes
[student@workstation ~]$ oslab finish selinux-modes
```
