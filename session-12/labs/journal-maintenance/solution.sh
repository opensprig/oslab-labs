#!/usr/bin/env bash
# Walkthrough for journal-maintenance. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start journal-maintenance
ssh servera

# Save the disk space used by the journal in ~/disk-usage.txt
sudo journalctl --disk-usage > ~/disk-usage.txt
cat ~/disk-usage.txt

# Save the list of boots in ~/boots.txt
sudo journalctl --list-boots --no-pager > ~/boots.txt
cat ~/boots.txt

# Shrink the archived journal to 100 MB and save the result in ~/vacuum.txt
sudo journalctl --vacuum-size=100M 2>&1 | tee ~/vacuum.txt

# Let student read the whole journal without sudo
sudo usermod -aG systemd-journal student
id student

# Grade on workstation
oslab grade journal-maintenance
