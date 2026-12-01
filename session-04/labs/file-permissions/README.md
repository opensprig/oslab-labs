# Control Access to Files

Set up a shared project directory with correct owners, group inheritance, default permissions and a sticky shared directory on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation to check the result.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start file-permissions` |
| Grade | `oslab grade file-permissions` |
| Finish | `oslab finish file-permissions` |

## Tasks

1. **Start the lab and log in to servera** Setup creates the group project and the users pat and sam.
2. **Add pat and sam to the group project**
3. **Create /srv/project: owner root, group project, mode 2770** New files must inherit the group project.
4. **Create /srv/project/notes.txt with group project and mode 640**
5. **Create /srv/project/run.sh owned by root:project with mode 750**
6. **Create /srv/shared where everyone can write but only owners delete**
7. **Set umask 027 for sam in his ~/.bashrc**
8. **Check inheritance as pat** Create a file as pat inside /srv/project and look at its group.
9. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
