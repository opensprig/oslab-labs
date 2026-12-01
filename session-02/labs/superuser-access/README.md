# Guided exercise: superuser-access

## Outcomes
- Explain the difference between `su` and `sudo`.
- Give a user full administrative rights with the `wheel` group.
- Allow another user to run exactly one command as root through a file in `/etc/sudoers.d`.

**Run on:** `servera`.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start superuser-access
[student@workstation ~]$ ssh servera
```
Setup creates the users `devuser` and `opsuser` (password `redhat123`). Neither can use sudo yet.

## Instructions
1. See who you are and what sudo allows you.
   ```
   [student@servera ~]$ id
   uid=1000(student) gid=1000(student) groups=1000(student),10(wheel)
   [student@servera ~]$ sudo -l
   User student may run the following commands on servera:
       (ALL) NOPASSWD: ALL
   ```
   You can use sudo because `student` is in the `wheel` group (and the lab also gives passwordless sudo).
2. Switch to root with `su -` (root password: `redhat`).
   ```
   [student@servera ~]$ su -
   Password:
   [root@servera ~]# whoami
   root
   [root@servera ~]# exit
   ```
3. Compare `sudo` with `sudo -u`.
   ```
   [student@servera ~]$ sudo whoami
   root
   [student@servera ~]$ sudo -u devuser whoami
   devuser
   ```
   Plain `sudo` runs as root; `-u` runs as the user you name.
4. Prove that `devuser` has no sudo rights yet.
   ```
   [student@servera ~]$ su - devuser
   Password:
   [devuser@servera ~]$ sudo whoami
   [sudo] password for devuser:
   devuser is not in the sudoers file.  This incident will be reported.
   [devuser@servera ~]$ exit
   ```
5. Add `devuser` to the `wheel` group. `-a` appends, `-G` names the group. Without `-a` you would remove the user's other groups.
   ```
   [student@servera ~]$ sudo usermod -aG wheel devuser
   [student@servera ~]$ id devuser
   uid=1001(devuser) gid=1001(devuser) groups=1001(devuser),10(wheel)
   ```
6. Test again as `devuser` (password `redhat123`).
   ```
   [student@servera ~]$ su - devuser
   [devuser@servera ~]$ sudo whoami
   root
   [devuser@servera ~]$ exit
   ```
7. Let `opsuser` run only `systemctl status sshd`. Create the file with `visudo`, which checks the syntax before saving.
   ```
   [student@servera ~]$ sudo visudo -f /etc/sudoers.d/opsuser
   ```
   Type this one line, then save and quit (it is Vim: `i`, type, `Esc`, `:wq`):
   ```
   opsuser ALL=(root) /usr/bin/systemctl status sshd
   ```
   Read it as: user `opsuser`, on any host, as `root`, may run this exact command.
8. Test as `opsuser` (password `redhat123`).
   ```
   [student@servera ~]$ su - opsuser
   [opsuser@servera ~]$ sudo systemctl status sshd
   (shows the status of sshd)
   [opsuser@servera ~]$ sudo systemctl restart sshd
   Sorry, user opsuser is not allowed to execute '/usr/bin/systemctl restart sshd' as root on servera.
   [opsuser@servera ~]$ exit
   ```

## Verify your work (before grading)
Run these as `student` on servera. Each line shows what you must see.

| Check | Command | Good result |
|---|---|---|
| devuser is in wheel and keeps its own group | `id devuser` | shows `wheel` **and** `devuser` |
| opsuser is **not** in wheel | `id opsuser` | no `wheel` |
| The file exists with the right mode | `ls -l /etc/sudoers.d/opsuser` | `-r--r-----` (0440), owner root |
| The file is valid | `sudo visudo -cf /etc/sudoers.d/opsuser` | `parsed OK` |
| What opsuser may run | `sudo -l -U opsuser` | only `(root) /usr/bin/systemctl status sshd` |

If the mode is not 0440, fix it: `sudo chmod 0440 /etc/sudoers.d/opsuser`.

## Grade
On workstation: `oslab grade superuser-access`. Expected: `Result: 8 of 8 checks passed.`

## Finish
`oslab finish superuser-access` (on workstation).

## Think about it
- Why is `visudo` safer than editing a sudoers file with a normal editor?
- Why do administrators prefer `sudo` over sharing the root password?
