#!/usr/bin/env bash
# Walkthrough for boot-analysis. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start boot-analysis
ssh servera

# Save the boot time in ~/boot-time.txt
systemd-analyze > ~/boot-time.txt
cat ~/boot-time.txt

# Save the critical chain in ~/chain.txt
systemd-analyze critical-chain --no-pager > ~/chain.txt
cat ~/chain.txt

# Create a boot chart in ~/boot.svg
systemd-analyze plot > ~/boot.svg
ls -lh ~/boot.svg

# Disable labslow.service so it no longer runs at boot
systemctl list-unit-files --state=enabled | grep labslow
sudo systemctl disable labslow
systemctl is-enabled labslow || true    # prints disabled (is-enabled exits 1 when a unit is not enabled)

# Grade on workstation
oslab grade boot-analysis
