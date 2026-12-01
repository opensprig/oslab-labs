#!/usr/bin/env bash
# Walkthrough for process-control. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start process-control
ssh servera

# Find the PID of labhog.sh and save it in ~/hog.pid
pgrep -f labhog.sh > ~/hog.pid
cat ~/hog.pid

# Set the niceness of labhog.sh to 15
renice -n 15 -p $(cat ~/hog.pid)
ps -o pid,ni,stat,cmd -p $(cat ~/hog.pid)

# Pause labhog.sh with a signal (do not kill it)
kill -STOP $(cat ~/hog.pid)
ps -o pid,stat,cmd -p $(cat ~/hog.pid)

# Terminate the process sleep 7777
kill $(pgrep -f "sleep 7777")

# Start sleep 6666 in the background with niceness 10 so it survives logout
nohup nice -n 10 sleep 6666 >/dev/null 2>&1 &

# Grade on workstation
oslab grade process-control

