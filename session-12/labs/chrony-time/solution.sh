#!/usr/bin/env bash
# Walkthrough for chrony-time. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start chrony-time
ssh servera

# Save the output of timedatectl in ~/timedate.txt
timedatectl > ~/timedate.txt
cat ~/timedate.txt

# Save the output of chronyc tracking in ~/tracking.txt
chronyc tracking > ~/tracking.txt
cat ~/tracking.txt

# Save the output of chronyc sources -v in ~/sources.txt
chronyc sources -v > ~/sources.txt
cat ~/sources.txt

# Let chronyd step the clock in the first 3 updates if it is off by more than 1 second
grep makestep /etc/chrony.conf
sudo sed -i -E 's/^makestep.*/makestep 1.0 3/' /etc/chrony.conf
grep makestep /etc/chrony.conf

# Let this server serve time to 172.25.250.0/24
echo 'allow 172.25.250.0/24' | sudo tee -a /etc/chrony.conf
sudo systemctl restart chronyd
systemctl is-active chronyd

# Grade on workstation
oslab grade chrony-time
