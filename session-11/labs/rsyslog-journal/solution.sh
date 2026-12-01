#!/usr/bin/env bash
# Walkthrough for rsyslog-journal. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start rsyslog-journal
ssh servera

# Send the message lab-start-ok with the tag labtag
logger -t labtag "lab-start-ok"

# Find that message in the journal and save the result in ~/journal-find.txt
journalctl -t labtag > ~/journal-find.txt
cat ~/journal-find.txt

# Create an rsyslog rule that writes local5 messages to /var/log/lab5.log
echo "local5.*    /var/log/lab5.log" | sudo tee /etc/rsyslog.d/lab.conf
sudo systemctl restart rsyslog

# Send hello lab5 with facility local5 and read it in the new file
logger -p local5.info "hello lab5"
sudo tail /var/log/lab5.log

# Save all error-level messages of this boot to ~/errors.txt
sudo journalctl -b -p err > ~/errors.txt

# Grade on workstation
oslab grade rsyslog-journal

