# Guided exercise: job-control

## Outcomes
- Start a background job with `nohup` and `&`.
- Suspend a foreground job with Ctrl+Z and resume it in the background with `bg`.
- Stop processes by name and by user with `pkill`.
- Look up signal numbers with `kill -l`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start job-control
[student@workstation ~]$ ssh servera
```
Setup started one `labsleep 3004` process as `student`, and three `labsleep` processes as the user `tester`. `labsleep` is a copy of the `sleep` command with another name, so it is easy to find with `ps`.

## Instructions
1. **Start sleep 3001 in the background so that it survives a logout**
   A normal background job (started with `&`) receives a hangup signal when you log out and stops. `nohup` makes the command ignore that signal.
   Start `sleep 3001` with `nohup` and put it in the background with `&`. Use `jobs` to see it and `ps -u student` to find it.
   ```
   [student@servera ~]$ nohup sleep 3001 &
   [student@servera ~]$ jobs
   [student@servera ~]$ ps -u student -o pid,stat,cmd | grep '[s]leep 3001'
   ```
2. **Run sleep 3002 in the foreground, suspend it with Ctrl+Z and resume it in the background**
   Run `sleep 3002` normally, without `&`. Your terminal waits. Press **Ctrl+Z** to suspend (stop) the job: the shell prints `Stopped`. Then type `bg` to let it continue in the background.
   `jobs` shows the state: `Stopped` before `bg` and `Running` after it. Leave the job running.
   ```
   [student@servera ~]$ sleep 3002
   # press Ctrl+Z, then:
   [student@servera ~]$ bg
   [student@servera ~]$ jobs
   ```
3. **Stop the labsleep process that belongs to student**
   Setup started `labsleep 3004` for you. Find it with `ps` or `pgrep -a labsleep`, and end it with `kill` (by PID) or `pkill` (by name). By default these send signal 15 (SIGTERM), which asks the process to stop politely.
   Take care to stop only that process. Do not touch the `sleep 3001` and `sleep 3002` jobs.
   ```
   [student@servera ~]$ pgrep -a labsleep
   [student@servera ~]$ pkill -u student labsleep
   [student@servera ~]$ pgrep -a labsleep
   ```
4. **Stop every process of the user tester**
   The user `tester` has three `labsleep` processes. To stop **all** processes of one user at once, use `pkill` with the user option (`-u`). You need `sudo`, because they belong to another user.
   Do not delete the account: only stop its processes. Confirm with `pgrep -u tester`, which should print nothing.
   ```
   [student@servera ~]$ pgrep -u tester -a
   [student@servera ~]$ sudo pkill -u tester
   [student@servera ~]$ pgrep -u tester -a
   ```
5. **Save the numbers of the signals TERM, KILL and HUP in ~/signals.txt**
   Each signal has a name and a number. `kill -l` lists them all, and `kill -l NAME` prints the number of one signal. You can give several names at once.
   Save the numbers of `TERM`, `KILL` and `HUP`, **in that order**, one per line, in `/home/student/signals.txt` (also written `~/signals.txt`). The file should hold three lines.
   ```
   [student@servera ~]$ kill -l TERM KILL HUP > ~/signals.txt
   [student@servera ~]$ cat ~/signals.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade job-control
[student@workstation ~]$ oslab finish job-control
```
