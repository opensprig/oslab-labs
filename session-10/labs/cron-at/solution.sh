#!/usr/bin/env bash
# Walkthrough for cron-at. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start cron-at
ssh servera

# Add a crontab entry for student that runs /home/student/backup.sh at 02:30 on weekdays
(crontab -l 2>/dev/null; echo '30 2 * * 1-5 /home/student/backup.sh') | crontab -
crontab -l

# Create /etc/cron.d/labreport to run labreport.sh as root every day at 06:00
echo '0 6 * * * root /usr/local/bin/labreport.sh' | sudo tee /etc/cron.d/labreport
cat /etc/cron.d/labreport

# Queue an at job that creates ~/at-ran in two hours
echo 'touch /home/student/at-ran' | at now + 2 hours
atq

# Remove the at job that would create /home/student/oldjob.done
atq
at -c JOBNUMBER | tail -n 3   # use the number of the old job
atrm JOBNUMBER

# Grade on workstation
oslab grade cron-at
