#!/usr/bin/env bash
# Walkthrough for firewalld-zones. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start firewalld-zones
ssh servera

# Create the permanent zone labzone and reload
sudo firewall-cmd --permanent --new-zone=labzone
sudo firewall-cmd --reload
firewall-cmd --get-zones

# Allow the services http and https in labzone permanently
sudo firewall-cmd --permanent --zone=labzone --add-service=http --add-service=https
sudo firewall-cmd --permanent --zone=labzone --list-services

# Allow the port 9090/tcp in labzone permanently
sudo firewall-cmd --permanent --zone=labzone --add-port=9090/tcp
sudo firewall-cmd --permanent --zone=labzone --list-ports

# Bind the source 10.99.0.0/24 to labzone
sudo firewall-cmd --permanent --zone=labzone --add-source=10.99.0.0/24
sudo firewall-cmd --permanent --zone=labzone --list-sources

# Reload the firewall and save the zone in ~/labzone.txt
sudo firewall-cmd --reload
firewall-cmd --zone=labzone --list-all | tee ~/labzone.txt

# Grade on workstation
oslab grade firewalld-zones
