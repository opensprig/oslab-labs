#!/usr/bin/env bash
# Walkthrough for firewall-ports. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start firewall-ports
ssh servera

# Try to start httpd and find out why it fails
sudo systemctl start httpd
sudo ausearch -m avc -ts recent | tail -3

# Allow httpd to use TCP port 8082 in SELinux
sudo semanage port -a -t http_port_t -p tcp 8082

# Start httpd and enable it at boot
sudo systemctl enable --now httpd

# Open TCP port 8082 in the firewall permanently and reload
sudo firewall-cmd --permanent --add-port=8082/tcp
sudo firewall-cmd --reload
sudo firewall-cmd --list-ports

# From workstation, test the site
curl http://servera.lab.example.com:8082

# Grade on workstation
oslab grade firewall-ports

