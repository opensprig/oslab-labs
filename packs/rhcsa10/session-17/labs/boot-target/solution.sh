#!/usr/bin/env bash
# Walkthrough for boot-target. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start boot-target
ssh servera

# Make multi-user.target the default target
systemctl get-default
sudo systemctl set-default multi-user.target

# Add the kernel argument lab=boot to every installed kernel
sudo grubby --update-kernel=ALL --args="lab=boot"
sudo grubby --info=DEFAULT

# Save the ten slowest boot units in ~/blame.txt
systemd-analyze blame | head -10 > ~/blame.txt

# Save the error messages of this boot in ~/boot-errors.txt
sudo journalctl -b -p err > ~/boot-errors.txt

# Grade on workstation
oslab grade boot-target

