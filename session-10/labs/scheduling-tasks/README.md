# Schedule a Recurring System Task with Cron

Schedule tasks on servera with cron, at and a systemd timer, and create a temporary directory rule. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start scheduling-tasks` |
| Grade | `oslab grade scheduling-tasks` |
| Finish | `oslab finish scheduling-tasks` |

## Tasks

1. **Start the lab and log in to servera** Setup installs cron and at, and creates /usr/local/bin/labbackup.sh and the service labtimer.service.
2. **As student, schedule a job every 5 minutes that runs: logger labcron**
3. **Create /etc/cron.d/labbackup: run labbackup.sh as root at 02:30 on weekdays** A file in /etc/cron.d needs the user name field.
4. **Queue an at job in two hours that creates /tmp/at-ran**
5. **Create labtimer.timer to run daily at 03:00 and enable it**
6. **Create /run/lab-tmp (mode 0750, root:root, cleaned after 1 day) with tmpfiles.d**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
