#!/usr/bin/env bash
# Walkthrough for users-groups-passwords. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start users-groups-passwords
ssh servera

# Create the groups developers (GID 30000) and ops
sudo groupadd -g 30000 developers
sudo groupadd ops

# Create alice with primary group developers
sudo useradd -g developers alice

# Create bob with supplementary group developers
sudo useradd -G developers bob

# Create dave and add him to ops
sudo useradd dave
sudo usermod -aG ops dave

# Set the password of alice and bob to redhat123
echo redhat123 | sudo passwd --stdin alice
echo redhat123 | sudo passwd --stdin bob

# Alice: maximum password age 90 days, warning 7 days
sudo chage -M 90 -W 7 alice
sudo chage -l alice

# Force bob to change his password at next login
sudo chage -d 0 bob

# Make dave's account expire on 2030-01-01
sudo chage -E 2030-01-01 dave

# Delete the group temp-team
sudo groupdel temp-team

# Grade on workstation
oslab grade users-groups-passwords

