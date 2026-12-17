# Guided exercise: service-control

## Outcomes
- Start, stop and check a service with `systemctl`.
- Enable a service so that it starts at boot.
- Mask a service to block it completely.
- List failed units and reset their state.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start service-control
[student@workstation ~]$ ssh servera
```
Setup created three small services on servera: `labping.service` (writes the time to `/var/log/labping.log`), `labold.service` and `labbroken.service` (which always fails).

## Instructions
1. **Start labping.service**
   A service is a program that systemd starts and watches. `systemctl start NAME` starts it **now**. Use `sudo`, because system services belong to root.
   After starting, check `systemctl status labping` (press `q` to leave it). It should be `active (running)`. Every five seconds it adds a line to `/var/log/labping.log`.
   ```
   [student@servera ~]$ sudo systemctl start labping
   [student@servera ~]$ systemctl status labping
   [student@servera ~]$ sudo tail -n 3 /var/log/labping.log
   ```
2. **Enable labping.service so that it starts at boot**
   Starting a service and enabling it are different things. `start` runs it now but forgets after a reboot. `enable` creates a link so that it starts at every boot. Enable `labping` (you can do both at once with `enable --now`).
   Check with `systemctl is-enabled labping`, which should print `enabled`.
   ```
   [student@servera ~]$ sudo systemctl enable labping
   [student@servera ~]$ systemctl is-enabled labping
   ```
3. **Mask labold.service**
   **Masking** links the unit to `/dev/null`, so it cannot be started by anyone or by another unit, not even by hand. It is stronger than `disable`.
   Mask `labold`, then try `sudo systemctl start labold`: systemd refuses. Check with `systemctl is-enabled labold`, which prints `masked`.
   ```
   [student@servera ~]$ sudo systemctl mask labold
   [student@servera ~]$ systemctl is-enabled labold
   [student@servera ~]$ sudo systemctl start labold
   ```
4. **List the failed units and save the failed service name in ~/failed.txt**
   `systemctl --failed` shows units that ended with an error. One of the lab services failed when setup started it.
   Find it, and save its **unit name** (for example `name.service`) in `/home/student/failed.txt` (also written `~/failed.txt`). Look at its status with `systemctl status NAME` to see why it failed.
   ```
   [student@servera ~]$ systemctl --failed
   [student@servera ~]$ echo labbroken.service > ~/failed.txt
   ```
5. **Clear the failed state of labbroken.service**
   A unit stays in the `failed` state until you clear it, even after the problem is fixed. `systemctl reset-failed NAME` removes the record.
   Run it for `labbroken` and check that `systemctl --failed` no longer lists it.
   ```
   [student@servera ~]$ sudo systemctl reset-failed labbroken
   [student@servera ~]$ systemctl --failed
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade service-control
[student@workstation ~]$ oslab finish service-control
```
