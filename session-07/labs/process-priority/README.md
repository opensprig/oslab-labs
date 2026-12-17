# Guided exercise: process-priority

## Outcomes
- Find the busiest process with `top` or `ps`.
- Start a process with a chosen niceness.
- Change the niceness of running processes with `renice`, and know when `sudo` is needed.
- Read the load average.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start process-priority
[student@workstation ~]$ ssh servera
```
Setup started three background scripts as `student`: `labburn-a` (uses a lot of CPU), `labburn-b` and `labburn-c` (use a little).

## Instructions
1. **Find the process that uses the most CPU and save its PID in ~/top-cpu.pid**
   Run `top` (press `q` to quit) or `ps aux --sort=-%cpu | head` and look at the **%CPU** column. One of the three `labburn` scripts uses far more CPU than the others.
   Save **only the PID** of that process in `/home/student/top-cpu.pid` (also written `~/top-cpu.pid`).
   ```
   [student@servera ~]$ ps aux --sort=-%cpu | head -5
   [student@servera ~]$ pgrep -x labburn-a > ~/top-cpu.pid
   [student@servera ~]$ cat ~/top-cpu.pid
   ```
2. **Start sleep 4001 in the background with niceness 10**
   The **niceness** of a process ranges from -20 (highest priority) to 19 (lowest). A normal command starts at 0. `nice -n 10 COMMAND` starts it with niceness 10, so it gives way to other work.
   Start `sleep 4001` that way in the background (`&`) and check the `NI` column with `ps -o pid,ni,cmd -C sleep`.
   ```
   [student@servera ~]$ nice -n 10 sleep 4001 &
   [student@servera ~]$ ps -o pid,ni,cmd -C sleep
   ```
3. **Change the niceness of labburn-b to 19**
   `renice` changes the niceness of a process that is already running. A normal user may only **raise** the niceness (lower the priority) of their own processes, so this needs no `sudo`.
   Find the PID of `labburn-b` (`pgrep -x labburn-b`) and give it niceness 19.
   ```
   [student@servera ~]$ renice -n 19 -p $(pgrep -x labburn-b)
   [student@servera ~]$ ps -o pid,ni,cmd -p $(pgrep -x labburn-b)
   ```
4. **Give labburn-c a niceness of -5**
   A **negative** niceness gives a process more CPU time, so only root may set it. Use `sudo renice`. The option `-n` takes the new value, and a leading minus is part of the number: `-n -5`.
   Check the result with `ps -o pid,ni,cmd -p PID`.
   ```
   [student@servera ~]$ sudo renice -n -5 -p $(pgrep -x labburn-c)
   [student@servera ~]$ ps -o pid,ni,cmd -p $(pgrep -x labburn-c)
   ```
5. **Save the output of uptime in ~/load.txt**
   The **load average** shows how many processes wanted the CPU over the last 1, 5 and 15 minutes. `uptime` prints it. Save the output of the command in `/home/student/load.txt` (also written `~/load.txt`).
   With one busy script on a one-CPU machine you should see a load average near 1.
   ```
   [student@servera ~]$ uptime > ~/load.txt
   [student@servera ~]$ cat ~/load.txt
   ```
6. **Stop the CPU-heavy labburn-a process**
   Now that you have found the busy process, end it with `kill` using its PID, as you saved in `~/top-cpu.pid`.
   Leave `labburn-b` and `labburn-c` running with the priorities you gave them. Run `top` again: the load should drop.
   ```
   [student@servera ~]$ kill $(cat ~/top-cpu.pid)
   [student@servera ~]$ pgrep -a labburn
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade process-priority
[student@workstation ~]$ oslab finish process-priority
```
