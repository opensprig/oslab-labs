#!/usr/bin/env bash
# Walkthrough for systemd-services. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start systemd-services
ssh servera

# Start labping now and enable it at boot
sudo systemctl enable --now labping
systemctl status labping

# Install httpd, then start it and enable it at boot
sudo dnf install -y httpd
sudo systemctl enable --now httpd

# Stop labold and disable it at boot
sudo systemctl disable --now labold

# Mask labmasked so nothing can start it
sudo systemctl mask labmasked
systemctl is-enabled labmasked || true  # prints masked (is-enabled exits 1 when a unit is not enabled)

# Restart httpd and check its status
sudo systemctl restart httpd
systemctl status httpd

# Grade on workstation
oslab grade systemd-services

