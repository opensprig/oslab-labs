#!/usr/bin/env bash
# Walkthrough for timers-tmpfiles. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start timers-tmpfiles
ssh servera

# Create /etc/systemd/system/labtick.service that runs labtick.sh once
sudo tee /etc/systemd/system/labtick.service <<'EOF'
[Unit]
Description=Lab tick

[Service]
Type=oneshot
ExecStart=/usr/local/bin/labtick.sh
EOF

# Create /etc/systemd/system/labtick.timer that runs it every 2 minutes
sudo tee /etc/systemd/system/labtick.timer <<'EOF'
[Unit]
Description=Run labtick every 2 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=2min

[Install]
WantedBy=timers.target
EOF

# Reload systemd and enable and start labtick.timer
sudo systemctl daemon-reload
sudo systemctl enable --now labtick.timer
systemctl is-active labtick.timer

# Save the timer list for labtick in ~/timers.txt
systemctl list-timers --all labtick.timer > ~/timers.txt
cat ~/timers.txt

# Create a tmpfiles.d rule for /run/labtmp (mode 0750, owner student, cleaned after 1 day)
echo 'd /run/labtmp 0750 student student 1d' | sudo tee /etc/tmpfiles.d/labtmp.conf
sudo systemd-tmpfiles --create
ls -ld /run/labtmp

# Grade on workstation
oslab grade timers-tmpfiles
