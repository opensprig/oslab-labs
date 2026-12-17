#!/usr/bin/env bash
# Walkthrough for password-aging. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start password-aging
ssh servera

# Give ravi a minimum of 2 days, a maximum of 60 days and a warning of 10 days
sudo chage -m 2 -M 60 -W 10 ravi
sudo chage -l ravi

# Force lena to change her password at the next login
sudo chage -d 0 lena
sudo chage -l lena

# Set the account of ravi to expire on 2031-06-30
sudo chage -E 2031-06-30 ravi
sudo chage -l ravi

# Change the defaults for new users: maximum 90 days, minimum 1 day
sudo sed -i -E 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/; s/^PASS_MIN_DAYS.*/PASS_MIN_DAYS   1/' /etc/login.defs
grep -E '^PASS_(MAX|MIN)_DAYS' /etc/login.defs

# Create the user newhire and check that it received the new defaults
sudo useradd newhire
sudo chage -l newhire

# Save the aging details of ravi in ~/ravi-aging.txt
sudo chage -l ravi | tee ~/ravi-aging.txt >/dev/null
cat ~/ravi-aging.txt

# Grade on workstation
oslab grade password-aging
