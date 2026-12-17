#!/usr/bin/env bash
# Walkthrough for rsyslog-rules. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start rsyslog-rules
ssh servera

# Write all local6 messages to /var/log/lab6.log
echo 'local6.*    /var/log/lab6.log' | sudo tee /etc/rsyslog.d/lab6.conf
sudo systemctl restart rsyslog

# Also write local6 messages of priority err and worse to /var/log/lab6-err.log
echo 'local6.err    /var/log/lab6-err.log' | sudo tee -a /etc/rsyslog.d/lab6.conf
sudo systemctl restart rsyslog

# Send one local6.info and one local6.err message with logger
logger -p local6.info 'lab6 info message'
logger -p local6.err 'lab6 error message'
sudo cat /var/log/lab6.log
sudo cat /var/log/lab6-err.log

# Create /etc/logrotate.d/lab6 to rotate lab6.log weekly and keep 4 copies
sudo tee /etc/logrotate.d/lab6 <<'EOF'
/var/log/lab6.log {
    weekly
    rotate 4
    compress
    missingok
}
EOF
sudo logrotate -d /etc/logrotate.d/lab6

# Grade on workstation
oslab grade rsyslog-rules
