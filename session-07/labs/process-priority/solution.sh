#!/usr/bin/env bash
# Walkthrough for process-priority. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start process-priority
ssh servera

# Find the process that uses the most CPU and save its PID in ~/top-cpu.pid
ps aux --sort=-%cpu | head -5
pgrep -x labburn-a > ~/top-cpu.pid
cat ~/top-cpu.pid

# Start sleep 4001 in the background with niceness 10
nice -n 10 sleep 4001 &
ps -o pid,ni,cmd -C sleep

# Change the niceness of labburn-b to 19
renice -n 19 -p $(pgrep -x labburn-b)
ps -o pid,ni,cmd -p $(pgrep -x labburn-b)

# Give labburn-c a niceness of -5
sudo renice -n -5 -p $(pgrep -x labburn-c)
ps -o pid,ni,cmd -p $(pgrep -x labburn-c)

# Save the output of uptime in ~/load.txt
uptime > ~/load.txt
cat ~/load.txt

# Stop the CPU-heavy labburn-a process
kill $(cat ~/top-cpu.pid)
pgrep -a labburn

# Grade on workstation
oslab grade process-priority
