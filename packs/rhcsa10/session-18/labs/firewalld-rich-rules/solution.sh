#!/usr/bin/env bash
# Walkthrough for firewalld-rich-rules. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start firewalld-rich-rules
ssh servera

# Open 8443/tcp permanently in the default zone
firewall-cmd --get-default-zone
sudo firewall-cmd --permanent --add-port=8443/tcp
sudo firewall-cmd --permanent --list-ports

# Allow the service https permanently in the default zone
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --permanent --list-services

# Reject http from 192.0.2.0/24 with a rich rule
sudo firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.0.2.0/24" service name="http" reject'
sudo firewall-cmd --permanent --list-rich-rules

# Open 7777/tcp for the running firewall only, then reload
sudo firewall-cmd --add-port=7777/tcp
firewall-cmd --list-ports
sudo firewall-cmd --reload
firewall-cmd --list-ports

# Save the active rules of the default zone in ~/fw-list.txt
firewall-cmd --list-all > ~/fw-list.txt
cat ~/fw-list.txt

# Grade on workstation
oslab grade firewalld-rich-rules
