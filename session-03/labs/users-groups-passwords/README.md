# Manage Local Users and Groups

Create groups and users, control group membership, set passwords and apply password aging rules on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation to check the result.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start users-groups-passwords` |
| Grade | `oslab grade users-groups-passwords` |
| Finish | `oslab finish users-groups-passwords` |

## Tasks

1. **Start the lab and log in to servera** On workstation run `oslab start users-groups-passwords`, then `ssh servera`.
2. **Create the groups developers (GID 30000) and ops**
3. **Create alice with primary group developers**
4. **Create bob with supplementary group developers**
5. **Create dave and add him to ops** Create the user first, then add the group without removing others.
6. **Set the password of alice and bob to redhat123**
7. **Alice: maximum password age 90 days, warning 7 days**
8. **Force bob to change his password at next login**
9. **Make dave's account expire on 2030-01-01**
10. **Delete the group temp-team**
11. **Grade on workstation** `oslab grade users-groups-passwords` must pass every check.

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
