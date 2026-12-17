# Guided exercise: journal-filters

## Outcomes
- Filter the journal by unit with `-u` and by priority with `-p`.
- Limit the time range with `--since` and `--until`.
- Filter by a journal field such as the process owner.
- Write your own messages with `logger` and read them back.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start journal-filters
[student@workstation ~]$ ssh servera
```
Setup wrote five test messages with the tag `labfilter` and different priorities (from `info` to `err`).

## Instructions
1. **Save the last 10 messages of sshd.service in ~/sshd.txt**
   The journal is a database of messages from the system. `journalctl -u NAME` limits the output to one unit, and `-n 10` shows only the last ten lines. Add `--no-pager` so the output is plain text you can redirect.
   Save the result for `sshd.service` in `/home/student/sshd.txt` (also written `~/sshd.txt`). Use `sudo`, because normal users cannot read the whole journal.
   ```
   [student@servera ~]$ sudo journalctl -u sshd.service -n 10 --no-pager > ~/sshd.txt
   [student@servera ~]$ cat ~/sshd.txt
   ```
2. **Save only the messages of priority warning and worse from this boot in ~/priority.txt**
   Every message has a **priority** from 0 (emergency) to 7 (debug): emerg, alert, crit, err, warning, notice, info, debug. `journalctl -p warning` shows warning **and everything more serious**.
   Save the messages of this boot (`-b`) with that filter in `/home/student/priority.txt` (also written `~/priority.txt`). Include the test messages written by setup.
   ```
   [student@servera ~]$ sudo journalctl -b -p warning --no-pager > ~/priority.txt
   [student@servera ~]$ grep labfilter ~/priority.txt
   ```
3. **Save the messages of the tag labfilter in ~/tagged.txt**
   Setup logged its messages with a tag (also called a syslog identifier). Filter by that tag with `-t labfilter`. Save all five messages, whatever their priority, in `/home/student/tagged.txt` (also written `~/tagged.txt`).
   ```
   [student@servera ~]$ sudo journalctl -t labfilter --no-pager > ~/tagged.txt
   [student@servera ~]$ cat ~/tagged.txt
   ```
4. **Save the messages of the last 30 minutes in ~/recent.txt**
   Use `--since` and `--until` to cut a time range. They accept clock times (`"2026-12-01 10:30"`) and relative words (`"30 minutes ago"`, `yesterday`, `today`).
   Save everything from the last 30 minutes in `/home/student/recent.txt` (also written `~/recent.txt`).
   ```
   [student@servera ~]$ sudo journalctl --since '30 minutes ago' --no-pager > ~/recent.txt
   [student@servera ~]$ wc -l ~/recent.txt
   ```
5. **Log a message of your own and save it, found by your user ID, in ~/mine.txt**
   Use `logger "my message"` to write a message as `student`. Then find messages by a **journal field**: `journalctl _UID=1000` shows what was logged by processes of the user with UID 1000 (use `id -u` to check yours).
   Write the message `hello from student`, and save the journal lines for your UID that contain it in `/home/student/mine.txt` (also written `~/mine.txt`).
   ```
   [student@servera ~]$ logger 'hello from student'
   [student@servera ~]$ sudo journalctl _UID=$(id -u) --no-pager | grep 'hello from student' > ~/mine.txt
   [student@servera ~]$ cat ~/mine.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade journal-filters
[student@workstation ~]$ oslab finish journal-filters
```
