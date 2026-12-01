# Analyze and Store Logs

Make the system journal persistent, set the time zone and configure time synchronisation with chrony on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start journal-and-time` |
| Grade | `oslab grade journal-and-time` |
| Finish | `oslab finish journal-and-time` |

## Tasks

1. **Start the lab and log in to servera**
2. **Make the journal persistent**
3. **Limit the journal to 200 MB with SystemMaxUse** Use a drop-in file /etc/systemd/journald.conf.d/lab.conf.
4. **Set the time zone to Asia/Riyadh**
5. **Add the NTP server 172.25.250.9 with iburst to /etc/chrony.conf**
6. **Turn on NTP, restart chronyd and enable it at boot**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
