# Monitor and Manage Linux Processes

Find processes on servera, change the priority of a busy process, pause it with a signal, stop an unwanted process and start your own low-priority background job. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start process-control` |
| Grade | `oslab grade process-control` |
| Finish | `oslab finish process-control` |

## Tasks

1. **Start the lab and log in to servera** Setup starts a busy script (labhog.sh) and a sleep 7777 process.
2. **Find the PID of labhog.sh and save it in ~/hog.pid**
3. **Set the niceness of labhog.sh to 15**
4. **Pause labhog.sh with a signal (do not kill it)**
5. **Terminate the process sleep 7777**
6. **Start sleep 6666 in the background with niceness 10 so it survives logout**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
