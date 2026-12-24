#!/usr/bin/env bash
# Walkthrough for job-control. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start job-control
ssh servera

# Start sleep 3001 in the background so that it survives a logout
nohup sleep 3001 &
jobs
ps -u student -o pid,stat,cmd | grep '[s]leep 3001'

# Run sleep 3002 in the foreground, suspend it with Ctrl+Z and resume it in the background
sleep 3002
# press Ctrl+Z, then:
bg
jobs

# Stop the labsleep process that belongs to student
pgrep -a labsleep
pkill -u student labsleep
pgrep -a labsleep

# Stop every process of the user tester
pgrep -u tester -a
sudo pkill -u tester
pgrep -u tester -a

# Save the numbers of the signals TERM, KILL and HUP in ~/signals.txt
kill -l TERM KILL HUP > ~/signals.txt
cat ~/signals.txt

# Grade on workstation
oslab grade job-control
