# Manage Storage with Logical Volume Manager

Build a volume group from two extra disks on servera, create and mount a logical volume permanently and grow it online. The disks are normally /dev/sdb and /dev/sdc. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start lvm-storage` |
| Grade | `oslab grade lvm-storage` |
| Finish | `oslab finish lvm-storage` |

## Tasks

1. **Start the lab and log in to servera**
2. **Create a physical volume on the first disk (/dev/sdb)**
3. **Create the volume group vglab on it**
4. **Create a 300 MB logical volume lvdata in vglab**
5. **Format it with XFS and mount it on /lvdata permanently**
6. **Add the second disk (/dev/sdc) to vglab**
7. **Grow lvdata by 300 MB together with its file system**
8. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
