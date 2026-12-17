# Guided exercise: rsyslog-rules

## Outcomes
- Explain the facility and priority selectors of an rsyslog rule.
- Send different priorities of one facility to different files.
- Test rules with `logger -p`.
- Write a `logrotate` configuration.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start rsyslog-rules
[student@workstation ~]$ ssh servera
```
Setup installed `rsyslog` and `logrotate` and removed earlier lab rules.

## Instructions
1. **Write all local6 messages to /var/log/lab6.log**
   An rsyslog rule is `selector action`. The selector is `facility.priority`. `local6.*` means every priority of the facility `local6` (one of eight facilities, `local0` to `local7`, kept free for your own programs). The action is a file name.
   Create `/etc/rsyslog.d/lab6.conf` (use `sudo vim` or `sudo tee`) with the line `local6.*   /var/log/lab6.log`. Then restart `rsyslog`.
   ```
   [student@servera ~]$ echo 'local6.*    /var/log/lab6.log' | sudo tee /etc/rsyslog.d/lab6.conf
   [student@servera ~]$ sudo systemctl restart rsyslog
   ```
2. **Also write local6 messages of priority err and worse to /var/log/lab6-err.log**
   A priority in the selector means **that priority and higher**. `local6.err` matches `err`, `crit`, `alert` and `emerg`, but not `warning` or `info`.
   Add a second line to the same file: `local6.err   /var/log/lab6-err.log`. Restart `rsyslog` again so the new rule is read.
   ```
   [student@servera ~]$ echo 'local6.err    /var/log/lab6-err.log' | sudo tee -a /etc/rsyslog.d/lab6.conf
   [student@servera ~]$ sudo systemctl restart rsyslog
   ```
3. **Send one local6.info and one local6.err message with logger**
   `logger -p FACILITY.PRIORITY "text"` sends a message with the facility and priority you choose.
   Send `lab6 info message` with `local6.info` and `lab6 error message` with `local6.err`. Then read both files with `sudo cat`: the info message must appear **only** in `lab6.log`, the error message in **both** files.
   ```
   [student@servera ~]$ logger -p local6.info 'lab6 info message'
   [student@servera ~]$ logger -p local6.err 'lab6 error message'
   [student@servera ~]$ sudo cat /var/log/lab6.log
   [student@servera ~]$ sudo cat /var/log/lab6-err.log
   ```
4. **Create /etc/logrotate.d/lab6 to rotate lab6.log weekly and keep 4 copies**
   Log files grow. `logrotate` renames old logs, starts a new one and deletes the oldest. A file in `/etc/logrotate.d/` has the path of the log and then settings in braces:
   `/var/log/lab6.log {`
   `    weekly`
   `    rotate 4`
   `    compress`
   `    missingok`
   `}`
   Create it with `sudo tee`. Test it with `sudo logrotate -d /etc/logrotate.d/lab6` (the `-d` option only shows what would happen).
   ```
   [student@servera ~]$ sudo tee /etc/logrotate.d/lab6 <<'EOF'
   [student@servera ~]$ /var/log/lab6.log {
   [student@servera ~]$     weekly
   [student@servera ~]$     rotate 4
   [student@servera ~]$     compress
   [student@servera ~]$     missingok
   [student@servera ~]$ }
   [student@servera ~]$ EOF
   [student@servera ~]$ sudo logrotate -d /etc/logrotate.d/lab6
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade rsyslog-rules
[student@workstation ~]$ oslab finish rsyslog-rules
```
