#!/usr/bin/env bash
# Walkthrough for autofs-wildcard. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start autofs-wildcard
ssh servera

# Create the master map /etc/auto.master.d/homes.autofs for /remote
echo '/remote  /etc/auto.homes' | sudo tee /etc/auto.master.d/homes.autofs

# Create /etc/auto.homes with a wildcard entry for serverb:/export/homes
echo '*  -rw,sync  serverb:/export/homes/&' | sudo tee /etc/auto.homes

# Enable and start autofs
sudo systemctl enable --now autofs
systemctl is-active autofs

# Read /remote/user1/hello.txt and save it in ~/user1.txt
cat /remote/user1/hello.txt > ~/user1.txt
findmnt /remote/user1

# Read /remote/user2/hello.txt and save it in ~/user2.txt
cat /remote/user2/hello.txt > ~/user2.txt
findmnt /remote/user2

# Grade on workstation
oslab grade autofs-wildcard
