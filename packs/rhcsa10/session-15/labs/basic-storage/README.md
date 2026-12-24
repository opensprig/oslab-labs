# Manage Basic Storage

Partition the extra disk on servera, create and mount an XFS file system permanently and add swap space. The disk is normally /dev/sdb. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start basic-storage` |
| Grade | `oslab grade basic-storage` |
| Finish | `oslab finish basic-storage` |

## Tasks

1. **Start the lab and log in to servera** The empty disk is /dev/sdb unless you changed LAB_DISK1.
2. **Find the empty disk**
3. **Create a GPT label, a 500 MiB partition and a 256 MiB swap partition**
4. **Create an XFS file system on the first partition**
5. **Mount it on /data permanently using its UUID** Create /data, add the UUID line to /etc/fstab and test with mount -a.
6. **Create swap on the second partition, activate it and make it permanent**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
