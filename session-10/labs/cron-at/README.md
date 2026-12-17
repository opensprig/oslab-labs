# Guided exercise: cron-at

## Outcomes
- Write a cron schedule with the five time fields.
- Use a user crontab and a file in `/etc/cron.d`.
- Queue and remove one-time jobs with `at`, `atq` and `atrm`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start cron-at
[student@workstation ~]$ ssh servera
```
Setup installed the `cronie` and `at` packages (servera must be registered and able to reach its repositories) and started the cron and at services. It also left a script `/usr/local/bin/labreport.sh` and queued an `at` job for `student` that you will remove.

## Instructions
1. **Add a crontab entry for student that runs /home/student/backup.sh at 02:30 on weekdays**
   A cron entry has five time fields and then the command: **minute hour day-of-month month day-of-week**. `*` means every value, and `1-5` is Monday to Friday.
   Edit the crontab of `student` with `crontab -e` (the file does not need to exist: the entry only has to be there) and add the line:
   `30 2 * * 1-5 /home/student/backup.sh`
   List it with `crontab -l`.
   ```
   [student@servera ~]$ (crontab -l 2>/dev/null; echo '30 2 * * 1-5 /home/student/backup.sh') | crontab -
   [student@servera ~]$ crontab -l
   ```
2. **Create /etc/cron.d/labreport to run labreport.sh as root every day at 06:00**
   Files in `/etc/cron.d/` are system cron jobs. Their format has **one more field**: the user that runs the command, placed between the time fields and the command.
   Create `/etc/cron.d/labreport` with this one line (use `sudo tee`):
   `0 6 * * * root /usr/local/bin/labreport.sh`
   ```
   [student@servera ~]$ echo '0 6 * * * root /usr/local/bin/labreport.sh' | sudo tee /etc/cron.d/labreport
   [student@servera ~]$ cat /etc/cron.d/labreport
   ```
3. **Queue an at job that creates ~/at-ran in two hours**
   `at` runs a command **once**. Give the time as an argument and the command on standard input (end with Ctrl+D), or pipe it:
   `echo "touch ~/at-ran" | at now + 2 hours`
   List the queue with `atq`. Do not wait for it to run: the grader looks at the queue.
   ```
   [student@servera ~]$ echo 'touch /home/student/at-ran' | at now + 2 hours
   [student@servera ~]$ atq
   ```
4. **Remove the at job that would create /home/student/oldjob.done**
   Setup queued an unwanted job. Find it with `atq` (the first column is the job number) and look at what a job does with `at -c NUMBER`. Remove the right one with `atrm NUMBER`.
   Keep the job you created in the previous task.
   ```
   [student@servera ~]$ atq
   [student@servera ~]$ at -c JOBNUMBER | tail -n 3   # use the number of the old job
   [student@servera ~]$ atrm JOBNUMBER
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade cron-at
[student@workstation ~]$ oslab finish cron-at
```
