# Guided exercise: lvm-swap

## Outcomes
- Create a volume group and a logical volume for swap.
- Format it with `mkswap`, activate it and add it to `/etc/fstab`.
- Grow a swap volume with `lvextend`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start lvm-swap
[student@workstation ~]$ ssh servera
```
This lab uses the **second empty disk**, normally `/dev/sdc` (setting `LAB_DISK2`). Setup erased it. Run `oslab finish` for any other storage lab first.

## Instructions
1. **Create the volume group vgswap on /dev/sdc**
   Prepare the disk for LVM with `pvcreate /dev/sdc` and create the volume group `vgswap` on it with `vgcreate`. Use `sudo`, and check with `vgs`.
   ```
   [student@servera ~]$ sudo pvcreate /dev/sdc
   [student@servera ~]$ sudo vgcreate vgswap /dev/sdc
   [student@servera ~]$ sudo vgs
   ```
2. **Create the logical volume lvswap of 200 MiB**
   Create the volume with `lvcreate -n lvswap -L 200M vgswap`. Its device path is `/dev/vgswap/lvswap`.
   ```
   [student@servera ~]$ sudo lvcreate -n lvswap -L 200M vgswap
   [student@servera ~]$ sudo lvs vgswap
   ```
3. **Make it swap, activate it and add it to /etc/fstab**
   Format the volume as swap with `mkswap /dev/vgswap/lvswap` and activate it with `swapon /dev/vgswap/lvswap`. To make it permanent, add this line to `/etc/fstab`:
   `/dev/vgswap/lvswap  none  swap  defaults  0 0`
   Run `sudo systemctl daemon-reload` afterwards and check with `swapon --show`.
   ```
   [student@servera ~]$ sudo mkswap /dev/vgswap/lvswap
   [student@servera ~]$ sudo swapon /dev/vgswap/lvswap
   [student@servera ~]$ echo '/dev/vgswap/lvswap  none  swap  defaults  0 0' | sudo tee -a /etc/fstab
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ swapon --show
   ```
4. **Grow lvswap by 100 MiB and use the new size**
   Swap cannot be resized while it is in use. Do it in order: deactivate (`swapoff`), enlarge the volume (`lvextend -L +100M`), write the swap signature again with `mkswap` so the swap area uses the whole new size, and activate it again (`swapon`).
   The plus sign in `-L +100M` means **add** 100 MiB. Without it the volume would be set to exactly 100 MiB.
   ```
   [student@servera ~]$ sudo swapoff /dev/vgswap/lvswap
   [student@servera ~]$ sudo lvextend -L +100M /dev/vgswap/lvswap
   [student@servera ~]$ sudo mkswap /dev/vgswap/lvswap
   [student@servera ~]$ sudo swapon /dev/vgswap/lvswap
   [student@servera ~]$ swapon --show
   ```
5. **Save the swap status in ~/swap-lv.txt**
   Save the output of `swapon --show` in `/home/student/swap-lv.txt` (also written `~/swap-lv.txt`). It should show the swap volume with its new size.
   ```
   [student@servera ~]$ swapon --show > ~/swap-lv.txt
   [student@servera ~]$ cat ~/swap-lv.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade lvm-swap
[student@workstation ~]$ oslab finish lvm-swap
```
