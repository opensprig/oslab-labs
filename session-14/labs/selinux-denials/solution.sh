#!/usr/bin/env bash
# Walkthrough for selinux-denials. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start selinux-denials
ssh servera

# Request http://localhost/blog/ with curl and confirm the 403 error
curl -i http://localhost/blog/
ls -l /srv/blog

# Find the denial in the audit log and save it in ~/avc.txt
sudo ausearch -m avc -ts recent > ~/avc.txt
cat ~/avc.txt

# Write the target type of the denied file in ~/denied-type.txt
grep -o 'tcontext=[^ ]*' ~/avc.txt | head -1
sudo ls -Zd /srv/blog
# write the type name (third part of the context) into the file
echo TYPE > ~/denied-type.txt   # replace TYPE with the real type name

# Label /srv/blog and its content httpd_sys_content_t permanently
sudo semanage fcontext -a -t httpd_sys_content_t '/srv/blog(/.*)?'
sudo restorecon -Rv /srv/blog
ls -Zd /srv/blog

# Request the page again and check that it works
curl http://localhost/blog/

# Grade on workstation
oslab grade selinux-denials
