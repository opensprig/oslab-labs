# Session 16 - Logical Volume Manager

Topics: physical volumes, volume groups, logical volumes and extending storage online. Original labs written for OpenSprig.

## Labs

Do the labs in the order listed.

| Lab | Type | Machine |
|---|---|---|
| `lvm-storage` | graded | servera |
| `lvm-shrink-remove` | guided | servera |
| `lvm-swap` | guided | servera |

```
oslab start lvm-storage
oslab grade lvm-storage
oslab finish lvm-storage
```

## Before this session
Add two empty 1 GB virtual disks to servera (normally /dev/sdb and /dev/sdc). If the names differ, set LAB_DISK1 and LAB_DISK2 in ~/.oslab.env (see session 0).

## Attendance quiz
A 10-question quiz on the OpenSprig quiz portal is completed during the session.
