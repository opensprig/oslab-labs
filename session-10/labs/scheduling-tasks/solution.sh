#!/usr/bin/env bash
# Walkthrough for scheduling-tasks. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start scheduling-tasks
ssh servera

# As student, schedule a job every 5 minutes that runs: logger labcron
(crontab -l 2>/dev/null; echo "*/5 * * * * logger labcron") | crontab -
crontab -l

# Create /etc/cron.d/labbackup: run labbackup.sh as root at 02:30 on weekdays
echo "30 2 * * 1-5 root /usr/local/bin/labbackup.sh" | sudo tee /etc/cron.d/labbackup

# Queue an at job in two hours that creates /tmp/at-ran
echo "touch /tmp/at-ran" | at now + 2 hours
atq

# Create labtimer.timer to run daily at 03:00 and enable it
sudo tee /etc/systemd/system/labtimer.timer <<'EOF'
[Unit]
Description=Lab daily timer
[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true
[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now labtimer.timer
systemctl list-timers | grep lab

# Create /run/lab-tmp (mode 0750, root:root, cleaned after 1 day) with tmpfiles.d
echo "d /run/lab-tmp 0750 root root 1d" | sudo tee /etc/tmpfiles.d/lab.conf
sudo systemd-tmpfiles --create
ls -ld /run/lab-tmp

# Grade on workstation
oslab grade scheduling-tasks

