#!/usr/bin/env bash
# Walkthrough for selinux-troubleshooting. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start selinux-troubleshooting
ssh servera

# Try to start httpd and read why it fails
sudo systemctl start httpd
sudo ausearch -m avc -ts recent | tail

# Allow httpd to use TCP port 8888
sudo semanage port -a -t http_port_t -p tcp 8888

# Label /srv/labsite and its files httpd_sys_content_t permanently
sudo semanage fcontext -a -t httpd_sys_content_t "/srv/labsite(/.*)?"
sudo restorecon -Rv /srv/labsite

# Turn on httpd_enable_homedirs permanently
sudo setsebool -P httpd_enable_homedirs on

# Start httpd and enable it at boot
sudo systemctl enable --now httpd

# Test the site on port 8888
curl http://localhost:8888

# Grade on workstation
oslab grade selinux-troubleshooting

