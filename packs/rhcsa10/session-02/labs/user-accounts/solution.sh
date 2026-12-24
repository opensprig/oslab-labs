#!/usr/bin/env bash
# Walkthrough for user-accounts. Run on servera as student.
set -euo pipefail

sudo useradd -u 3001 -c "Maria Lopez" -s /bin/bash maria   # 1
id maria
sudo useradd -r -s /sbin/nologin svc-backup                # 2 -r = system account, no login shell
id svc-backup
sudo usermod -c "Tom Baker" -s /bin/sh tom                 # 3
sudo usermod -L tom                                        # 4 lock the password
sudo passwd -S tom
sudo userdel -r temp1                                      # 5 -r removes the home directory
grep -E '^(maria|svc-backup|tom):' /etc/passwd             # 6 name:x:UID:GID:comment:home:shell
