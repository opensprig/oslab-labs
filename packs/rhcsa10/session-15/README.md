# Session 15 - Partitions, File Systems and Swap

Topics: disk partitioning, XFS file systems, persistent mounts and swap space. Original labs written for OpenSprig.

## Labs

Do the labs in the order listed.

| Lab | Type | Machine |
|---|---|---|
| `basic-storage` | graded | servera |
| `partition-ext4` | guided | servera |
| `swap-file` | guided | servera |

```
oslab start basic-storage
oslab grade basic-storage
oslab finish basic-storage
```

## Before this session
Add one empty 1 GB virtual disk to servera. It normally appears as /dev/sdb. If yours has another name, set LAB_DISK1 in ~/.oslab.env (see session 0).

## Attendance quiz
A 10-question quiz on the OpenSprig quiz portal is completed during the session.
