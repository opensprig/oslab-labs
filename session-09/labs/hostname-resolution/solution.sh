#!/usr/bin/env bash
# Walkthrough for hostname-resolution. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start hostname-resolution
ssh servera

# Add the name labweb.example.com (alias labweb) for 10.99.0.50 to /etc/hosts
echo '10.99.0.50 labweb.example.com labweb' | sudo tee -a /etc/hosts
getent hosts labweb

# Save the hosts line of /etc/nsswitch.conf in ~/nss.txt
grep '^hosts' /etc/nsswitch.conf > ~/nss.txt
cat ~/nss.txt

# Save the DNS servers in use in ~/resolv.txt
cat /etc/resolv.conf > ~/resolv.txt
cat ~/resolv.txt

# Set the pretty host name to Lab Server A
sudo hostnamectl set-hostname "Lab Server A" --pretty
hostnamectl

# Save the IP address of servera in ~/servera-ip.txt
getent hosts servera | awk '{print $1}' > ~/servera-ip.txt
cat ~/servera-ip.txt

# Grade on workstation
oslab grade hostname-resolution
