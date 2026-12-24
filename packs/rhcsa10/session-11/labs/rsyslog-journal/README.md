# Interpret and Manage Syslog Events

Send log messages, find them in the journal, create an rsyslog rule that writes to its own file and collect recent errors on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start rsyslog-journal` |
| Grade | `oslab grade rsyslog-journal` |
| Finish | `oslab finish rsyslog-journal` |

## Tasks

1. **Start the lab and log in to servera**
2. **Send the message lab-start-ok with the tag labtag**
3. **Find that message in the journal and save the result in ~/journal-find.txt**
4. **Create an rsyslog rule that writes local5 messages to /var/log/lab5.log** Put the rule in /etc/rsyslog.d/lab.conf and restart rsyslog.
5. **Send hello lab5 with facility local5 and read it in the new file**
6. **Save all error-level messages of this boot to ~/errors.txt**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
