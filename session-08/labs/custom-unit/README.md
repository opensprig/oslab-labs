# Guided exercise: custom-unit

## Outcomes
- Write a service unit with `[Unit]`, `[Service]` and `[Install]` sections.
- Reload systemd after changing unit files.
- Add settings in a drop-in file without editing the original unit.
- Test the `Restart=` behaviour.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start custom-unit
[student@workstation ~]$ ssh servera
```
Setup created the program `/usr/local/bin/labhello.sh`, which writes a line to `/var/log/labhello.log` every 5 seconds. There is no unit for it yet.

## Instructions
1. **Create /etc/systemd/system/labhello.service for /usr/local/bin/labhello.sh**
   A service unit file has three sections. `[Unit]` describes it (`Description=`). `[Service]` says what to run (`ExecStart=` with the full path of the program). `[Install]` says when to enable it (`WantedBy=multi-user.target`, the normal multi-user boot target).
   Create the file `/etc/systemd/system/labhello.service` with `sudo vim` (or `sudo tee`) with those three sections, a description of your own, and `ExecStart=/usr/local/bin/labhello.sh`.
   ```
   [student@servera ~]$ sudo tee /etc/systemd/system/labhello.service <<'EOF'
   [student@servera ~]$ [Unit]
   [student@servera ~]$ Description=Lab hello logger
   [student@servera ~]$ 
   [student@servera ~]$ [Service]
   [student@servera ~]$ ExecStart=/usr/local/bin/labhello.sh
   [student@servera ~]$ 
   [student@servera ~]$ [Install]
   [student@servera ~]$ WantedBy=multi-user.target
   [student@servera ~]$ EOF
   ```
2. **Reload systemd and start labhello.service**
   systemd reads unit files once and keeps them in memory. After you create or change one, tell it to read the files again with `sudo systemctl daemon-reload`. Then start the service and check that it runs.
   ```
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo systemctl start labhello
   [student@servera ~]$ systemctl status labhello
   ```
3. **Enable labhello.service for the next boot**
   Use `systemctl enable` so the service also starts at boot. The `[Install]` section decides where the link is made. Confirm with `systemctl is-enabled labhello`.
   ```
   [student@servera ~]$ sudo systemctl enable labhello
   [student@servera ~]$ systemctl is-enabled labhello
   ```
4. **Add a drop-in file that sets Restart=always and RestartSec=2**
   Do not edit the original unit to change a setting. A **drop-in** file in `/etc/systemd/system/labhello.service.d/` adds or overrides settings and survives package updates.
   Create the directory, and in it a file named `restart.conf` with a `[Service]` section that contains `Restart=always` and `RestartSec=2`. (`sudo systemctl edit labhello` creates such a file for you in an editor.) Then run `sudo systemctl daemon-reload` and `sudo systemctl restart labhello`.
   ```
   [student@servera ~]$ sudo mkdir -p /etc/systemd/system/labhello.service.d
   [student@servera ~]$ sudo tee /etc/systemd/system/labhello.service.d/restart.conf <<'EOF'
   [student@servera ~]$ [Service]
   [student@servera ~]$ Restart=always
   [student@servera ~]$ RestartSec=2
   [student@servera ~]$ EOF
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo systemctl restart labhello
   ```
5. **Kill the main process and watch systemd restart it**
   Make the service fail on purpose: `sudo systemctl kill -s KILL labhello` sends signal 9 to its process. Because of `Restart=always`, systemd starts it again after two seconds.
   Wait a few seconds, then check that it is `active` again. `systemctl show labhello -p NRestarts` counts the restarts.
   ```
   [student@servera ~]$ sudo systemctl kill -s KILL labhello
   [student@servera ~]$ sleep 4
   [student@servera ~]$ systemctl status labhello
   [student@servera ~]$ systemctl show labhello -p NRestarts
   ```
6. **Save the full unit, including the drop-in, in ~/labhello-unit.txt**
   `systemctl cat NAME` prints the unit file **and** every drop-in, in the order systemd applies them. Save its output in `/home/student/labhello-unit.txt` (also written `~/labhello-unit.txt`). It should show both the original and the override.
   ```
   [student@servera ~]$ systemctl cat labhello > ~/labhello-unit.txt
   [student@servera ~]$ cat ~/labhello-unit.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade custom-unit
[student@workstation ~]$ oslab finish custom-unit
```
