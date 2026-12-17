# Guided exercise: timers-tmpfiles

## Outcomes
- Write a service unit and a matching timer unit.
- Enable and list timers with `systemctl`.
- Write a `tmpfiles.d` rule that creates a directory with the right owner and mode.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start timers-tmpfiles
[student@workstation ~]$ ssh servera
```
Setup created the script `/usr/local/bin/labtick.sh`, which adds a line to `/var/log/labtick.log`.

## Instructions
1. **Create /etc/systemd/system/labtick.service that runs labtick.sh once**
   A timer does not run a program itself: it **starts a service** with the same name. So first write the service. A job that runs once and ends uses `Type=oneshot`.
   Create `/etc/systemd/system/labtick.service` with a `[Unit]` description and a `[Service]` section with `Type=oneshot` and `ExecStart=/usr/local/bin/labtick.sh`. It needs no `[Install]` section, because the timer starts it.
   ```
   [student@servera ~]$ sudo tee /etc/systemd/system/labtick.service <<'EOF'
   [student@servera ~]$ [Unit]
   [student@servera ~]$ Description=Lab tick
   [student@servera ~]$ 
   [student@servera ~]$ [Service]
   [student@servera ~]$ Type=oneshot
   [student@servera ~]$ ExecStart=/usr/local/bin/labtick.sh
   [student@servera ~]$ EOF
   ```
2. **Create /etc/systemd/system/labtick.timer that runs it every 2 minutes**
   The timer unit has a `[Timer]` section that says **when**. `OnBootSec=1min` runs it one minute after boot, and `OnUnitActiveSec=2min` repeats it two minutes after each run. The `[Install]` section uses `WantedBy=timers.target`.
   Name the file `labtick.timer` so it matches the service.
   ```
   [student@servera ~]$ sudo tee /etc/systemd/system/labtick.timer <<'EOF'
   [student@servera ~]$ [Unit]
   [student@servera ~]$ Description=Run labtick every 2 minutes
   [student@servera ~]$ 
   [student@servera ~]$ [Timer]
   [student@servera ~]$ OnBootSec=1min
   [student@servera ~]$ OnUnitActiveSec=2min
   [student@servera ~]$ 
   [student@servera ~]$ [Install]
   [student@servera ~]$ WantedBy=timers.target
   [student@servera ~]$ EOF
   ```
3. **Reload systemd and enable and start labtick.timer**
   Run `sudo systemctl daemon-reload`, then enable **the timer** (not the service) and start it in one command: `sudo systemctl enable --now labtick.timer`.
   After a few minutes `sudo cat /var/log/labtick.log` shows the lines written by the service.
   ```
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo systemctl enable --now labtick.timer
   [student@servera ~]$ systemctl is-active labtick.timer
   ```
4. **Save the timer list for labtick in ~/timers.txt**
   `systemctl list-timers` shows each timer, when it runs next, when it ran last and which unit it starts. Add `--all` to include inactive timers, and give the name of one timer to filter.
   Save the output for `labtick.timer` in `/home/student/timers.txt` (also written `~/timers.txt`).
   ```
   [student@servera ~]$ systemctl list-timers --all labtick.timer > ~/timers.txt
   [student@servera ~]$ cat ~/timers.txt
   ```
5. **Create a tmpfiles.d rule for /run/labtmp (mode 0750, owner student, cleaned after 1 day)**
   Files in `/etc/tmpfiles.d/` describe directories and files that systemd must **create** at boot and **clean** when they get old. A line is: **type, path, mode, user, group, age**. The type `d` creates a directory.
   Create `/etc/tmpfiles.d/labtmp.conf` with:
   `d /run/labtmp 0750 student student 1d`
   Then apply it with `sudo systemd-tmpfiles --create`, and check with `ls -ld /run/labtmp`.
   ```
   [student@servera ~]$ echo 'd /run/labtmp 0750 student student 1d' | sudo tee /etc/tmpfiles.d/labtmp.conf
   [student@servera ~]$ sudo systemd-tmpfiles --create
   [student@servera ~]$ ls -ld /run/labtmp
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade timers-tmpfiles
[student@workstation ~]$ oslab finish timers-tmpfiles
```
