#!/usr/bin/env bash
# Walkthrough for service-control. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start service-control
ssh servera

# Start labping.service
sudo systemctl start labping
systemctl status labping
sudo tail -n 3 /var/log/labping.log

# Enable labping.service so that it starts at boot
sudo systemctl enable labping
systemctl is-enabled labping

# Mask labold.service
sudo systemctl mask labold
systemctl is-enabled labold || true     # prints masked (is-enabled exits 1 when a unit is not enabled)
sudo systemctl start labold

# List the failed units and save the failed service name in ~/failed.txt
systemctl --failed
echo labbroken.service > ~/failed.txt

# Clear the failed state of labbroken.service
sudo systemctl reset-failed labbroken
systemctl --failed

# Grade on workstation
oslab grade service-control
