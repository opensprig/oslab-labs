# Control and Troubleshoot the Boot Process

Change the default boot target, add a kernel argument that survives reboots and collect boot timing and error information on servera. The lab does not need a reboot. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start boot-target` |
| Grade | `oslab grade boot-target` |
| Finish | `oslab finish boot-target` |

## Tasks

1. **Start the lab and log in to servera** Setup changes the default target to graphical.target.
2. **Make multi-user.target the default target**
3. **Add the kernel argument lab=boot to every installed kernel**
4. **Save the ten slowest boot units in ~/blame.txt**
5. **Save the error messages of this boot in ~/boot-errors.txt**
6. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.

## Optional console exercises (not graded)
Take a snapshot first. At the console: (1) boot servera into `rescue.target` by editing the GRUB entry; (2) add a wrong line to `/etc/fstab`, boot into the emergency shell, remount root read-write, fix the line and reboot.
