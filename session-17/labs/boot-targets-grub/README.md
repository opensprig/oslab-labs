# Guided exercise: boot-targets-grub

## Outcomes
- List targets and read the default target.
- Show unit dependencies with `systemctl list-dependencies`.
- Change `/etc/default/grub` and regenerate `grub.cfg`.
- Read boot entries with `grubby`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start boot-targets-grub
[student@workstation ~]$ ssh servera
```
This lab changes the boot loader configuration, so take a snapshot first. Setup saved a copy of `/etc/default/grub` and the lab restores it when you finish.

## Instructions
1. **Save the default target in ~/default-target.txt**
   A **target** is a group of units that stands for a state of the system. `multi-user.target` is a text login with networking, and `graphical.target` adds a graphical login. `systemctl get-default` prints the target used at boot.
   Save the output in `/home/student/default-target.txt` (also written `~/default-target.txt`).
   ```
   [student@servera ~]$ systemctl get-default > ~/default-target.txt
   [student@servera ~]$ cat ~/default-target.txt
   ```
2. **Save the list of loaded targets in ~/targets.txt**
   `systemctl list-units --type=target` shows the targets that are loaded and active. Add `--no-pager` to get plain text. Save the output in `/home/student/targets.txt` (also written `~/targets.txt`).
   ```
   [student@servera ~]$ systemctl list-units --type=target --no-pager > ~/targets.txt
   [student@servera ~]$ cat ~/targets.txt
   ```
3. **Save the first 20 dependencies of multi-user.target in ~/deps.txt**
   A target pulls in other units with its dependencies. `systemctl list-dependencies multi-user.target` shows them as a tree. Save the **first 20 lines** (use `head -n 20`) in `/home/student/deps.txt` (also written `~/deps.txt`).
   ```
   [student@servera ~]$ systemctl list-dependencies multi-user.target --no-pager | head -n 20 > ~/deps.txt
   [student@servera ~]$ cat ~/deps.txt
   ```
4. **Set GRUB_TIMEOUT=10 and regenerate the GRUB configuration**
   The boot menu waits `GRUB_TIMEOUT` seconds before it starts the default entry. The setting is in `/etc/default/grub`, but that file is only a **source**: the boot loader reads `/boot/grub2/grub.cfg`, which `grub2-mkconfig` creates from it.
   Set `GRUB_TIMEOUT=10` (change the line if it exists), then run `sudo grub2-mkconfig -o /boot/grub2/grub.cfg`. Take care to type the output file correctly.
   ```
   [student@servera ~]$ sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=10/' /etc/default/grub
   [student@servera ~]$ grep GRUB_TIMEOUT /etc/default/grub
   [student@servera ~]$ sudo grub2-mkconfig -o /boot/grub2/grub.cfg
   ```
5. **Save the default boot entry in ~/grubby.txt**
   `grubby` reads and changes the boot entries. `sudo grubby --info=DEFAULT` prints the entry that boots by default: the kernel file, the root device and the kernel arguments. Save the output in `/home/student/grubby.txt` (also written `~/grubby.txt`).
   ```
   [student@servera ~]$ sudo grubby --info=DEFAULT > ~/grubby.txt
   [student@servera ~]$ cat ~/grubby.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade boot-targets-grub
[student@workstation ~]$ oslab finish boot-targets-grub
```
