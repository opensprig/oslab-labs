# Guided exercise: chrony-time

## Outcomes
- Read the time settings with `timedatectl`.
- Read synchronization status with `chronyc tracking` and `chronyc sources`.
- Edit `/etc/chrony.conf` and restart `chronyd`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start chrony-time
[student@workstation ~]$ ssh servera
```
Setup installed `chrony`, started `chronyd` and restored a clean copy of `/etc/chrony.conf` (the original is kept in `/var/lib/lab-chrony.conf.orig`).

## Instructions
1. **Save the output of timedatectl in ~/timedate.txt**
   `timedatectl` shows the local time, the UTC time, the time zone, whether the clock is **synchronized**, and whether the NTP service is active.
   Save its output in `/home/student/timedate.txt` (also written `~/timedate.txt`) and read the line `System clock synchronized`.
   ```
   [student@servera ~]$ timedatectl > ~/timedate.txt
   [student@servera ~]$ cat ~/timedate.txt
   ```
2. **Save the output of chronyc tracking in ~/tracking.txt**
   `chronyc tracking` shows how far the system clock is from the reference, the stratum and the last update. The line `Leap status` should say `Normal` once the clock is in sync.
   Save the output in `/home/student/tracking.txt` (also written `~/tracking.txt`).
   ```
   [student@servera ~]$ chronyc tracking > ~/tracking.txt
   [student@servera ~]$ cat ~/tracking.txt
   ```
3. **Save the output of chronyc sources -v in ~/sources.txt**
   `chronyc sources -v` lists the time servers chronyd uses. The `-v` option prints a legend explaining the symbols. The one with `*` in the first columns is the source the clock follows.
   Save the output in `/home/student/sources.txt` (also written `~/sources.txt`).
   ```
   [student@servera ~]$ chronyc sources -v > ~/sources.txt
   [student@servera ~]$ cat ~/sources.txt
   ```
4. **Let chronyd step the clock in the first 3 updates if it is off by more than 1 second**
   Normally chrony changes the clock slowly. The `makestep` directive allows a quick jump at start-up: `makestep 1.0 3` means that, if the offset is more than **1.0** seconds, chrony may step the clock during the first **3** updates.
   Make sure `/etc/chrony.conf` has exactly this directive. If a `makestep` line exists, change it; otherwise add one.
   ```
   [student@servera ~]$ grep makestep /etc/chrony.conf
   [student@servera ~]$ sudo sed -i -E 's/^makestep.*/makestep 1.0 3/' /etc/chrony.conf
   [student@servera ~]$ grep makestep /etc/chrony.conf
   ```
5. **Let this server serve time to 172.25.250.0/24**
   A chrony client can also be a time server for its network. The directive `allow SUBNET` lets clients from that subnet ask for the time. Add `allow 172.25.250.0/24` to `/etc/chrony.conf`, then restart `chronyd`.
   Without a firewall rule for `ntp` (UDP 123) clients still could not connect, but the configuration is the first step.
   ```
   [student@servera ~]$ echo 'allow 172.25.250.0/24' | sudo tee -a /etc/chrony.conf
   [student@servera ~]$ sudo systemctl restart chronyd
   [student@servera ~]$ systemctl is-active chronyd
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade chrony-time
[student@workstation ~]$ oslab finish chrony-time
```
