#!/usr/bin/env bash
# Walkthrough for journal-and-time. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start journal-and-time
ssh servera

# Make the journal persistent
sudo mkdir -p /var/log/journal
sudo systemctl restart systemd-journald
journalctl --disk-usage

# Limit the journal to 200 MB with SystemMaxUse
sudo mkdir -p /etc/systemd/journald.conf.d
printf "[Journal]\nSystemMaxUse=200M\n" | sudo tee /etc/systemd/journald.conf.d/lab.conf
sudo systemctl restart systemd-journald

# Set the time zone to Asia/Riyadh
sudo timedatectl set-timezone Asia/Riyadh
timedatectl

# Add the NTP server 172.25.250.9 with iburst to /etc/chrony.conf
echo "server 172.25.250.9 iburst" | sudo tee -a /etc/chrony.conf

# Turn on NTP, restart chronyd and enable it at boot
sudo timedatectl set-ntp true
sudo systemctl enable --now chronyd
sudo systemctl restart chronyd
chronyc sources

# Grade on workstation
oslab grade journal-and-time

