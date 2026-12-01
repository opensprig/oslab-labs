#!/usr/bin/env bash
# Walkthrough for selinux-contexts. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start selinux-contexts
ssh servera

# Show the current SELinux mode and the mode set in the config file
getenforce
grep ^SELINUX= /etc/selinux/config

# Look at the label of /web/index.html
ls -Zd /web /web/index.html

# Add a default rule so /web and everything below it is labeled httpd_sys_content_t
sudo semanage fcontext -a -t httpd_sys_content_t "/web(/.*)?"

# Apply the rule to the existing files
sudo restorecon -Rv /web

# Save the new label of /web/index.html in ~/context.txt
ls -Z /web/index.html > ~/context.txt
cat ~/context.txt

# Grade on workstation
oslab grade selinux-contexts

