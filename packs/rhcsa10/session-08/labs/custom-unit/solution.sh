#!/usr/bin/env bash
# Walkthrough for custom-unit. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start custom-unit
ssh servera

# Create /etc/systemd/system/labhello.service for /usr/local/bin/labhello.sh
sudo tee /etc/systemd/system/labhello.service <<'EOF'
[Unit]
Description=Lab hello logger

[Service]
ExecStart=/usr/local/bin/labhello.sh

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd and start labhello.service
sudo systemctl daemon-reload
sudo systemctl start labhello
systemctl status labhello

# Enable labhello.service for the next boot
sudo systemctl enable labhello
systemctl is-enabled labhello

# Add a drop-in file that sets Restart=always and RestartSec=2
sudo mkdir -p /etc/systemd/system/labhello.service.d
sudo tee /etc/systemd/system/labhello.service.d/restart.conf <<'EOF'
[Service]
Restart=always
RestartSec=2
EOF
sudo systemctl daemon-reload
sudo systemctl restart labhello

# Kill the main process and watch systemd restart it
sudo systemctl kill -s KILL labhello
sleep 4
systemctl status labhello
systemctl show labhello -p NRestarts

# Save the full unit, including the drop-in, in ~/labhello-unit.txt
systemctl cat labhello > ~/labhello-unit.txt
cat ~/labhello-unit.txt

# Grade on workstation
oslab grade custom-unit
