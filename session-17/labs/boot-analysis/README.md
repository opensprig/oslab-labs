# Guided exercise: boot-analysis

## Outcomes
- Read boot time with `systemd-analyze`.
- Read the critical chain.
- Create a boot chart.
- Disable a unit that slows down the boot.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start boot-analysis
[student@workstation ~]$ ssh servera
```
Setup created the service `labslow.service`, which waits 20 seconds when it starts, and enabled it.

## Instructions
1. **Save the boot time in ~/boot-time.txt**
   `systemd-analyze` without options prints how long the last boot took, split into the time of the kernel, the initial RAM disk (initrd) and userspace. Save its output in `/home/student/boot-time.txt` (also written `~/boot-time.txt`). It starts with `Startup finished in`.
   ```
   [student@servera ~]$ systemd-analyze > ~/boot-time.txt
   [student@servera ~]$ cat ~/boot-time.txt
   ```
2. **Save the critical chain in ~/chain.txt**
   Units start in parallel, but some must wait for others. `systemd-analyze critical-chain` shows the **chain of units that decided how long the boot took**: the number after `@` is when the unit started and `+` is how long it ran.
   Save the output in `/home/student/chain.txt` (also written `~/chain.txt`).
   ```
   [student@servera ~]$ systemd-analyze critical-chain --no-pager > ~/chain.txt
   [student@servera ~]$ cat ~/chain.txt
   ```
3. **Create a boot chart in ~/boot.svg**
   `systemd-analyze plot` writes a graph of the boot as an SVG image on standard output. Redirect it into `/home/student/boot.svg` (also written `~/boot.svg`). You can open the file in a browser on a computer with a graphical screen.
   ```
   [student@servera ~]$ systemd-analyze plot > ~/boot.svg
   [student@servera ~]$ ls -lh ~/boot.svg
   ```
4. **Disable labslow.service so it no longer runs at boot**
   Check which services are enabled with `systemctl list-unit-files --state=enabled | grep lab`. The service `labslow` waits 20 seconds at every boot and nobody needs it.
   Disable it with `sudo systemctl disable labslow`. A disabled unit does not start at boot, but it can still be started by hand.
   ```
   [student@servera ~]$ systemctl list-unit-files --state=enabled | grep labslow
   [student@servera ~]$ sudo systemctl disable labslow
   [student@servera ~]$ systemctl is-enabled labslow
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade boot-analysis
[student@workstation ~]$ oslab finish boot-analysis
```
