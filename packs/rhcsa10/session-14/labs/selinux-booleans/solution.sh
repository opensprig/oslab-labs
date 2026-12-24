#!/usr/bin/env bash
# Walkthrough for selinux-booleans. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start selinux-booleans
ssh servera

# Save the httpd booleans in ~/httpd-bools.txt
getsebool -a | grep '^httpd_' > ~/httpd-bools.txt
wc -l ~/httpd-bools.txt

# Turn httpd_can_network_connect on permanently
sudo setsebool -P httpd_can_network_connect on
getsebool httpd_can_network_connect

# Turn ftpd_anon_write on for the running system only
sudo setsebool ftpd_anon_write on
sudo semanage boolean -l | grep ^ftpd_anon_write

# Turn httpd_enable_cgi off permanently
sudo setsebool -P httpd_enable_cgi off
getsebool httpd_enable_cgi

# Save the booleans you changed locally in ~/bools-local.txt
sudo semanage boolean -l -C > ~/bools-local.txt
cat ~/bools-local.txt

# Grade on workstation
oslab grade selinux-booleans
