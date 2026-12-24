# Control Services and Daemons

Start and enable a service, install and enable a web server, stop and disable an unwanted service and mask another so it cannot be started on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start systemd-services` |
| Grade | `oslab grade systemd-services` |
| Finish | `oslab finish systemd-services` |

## Tasks

1. **Start the lab and log in to servera** Setup creates the services labping, labold and labmasked.
2. **Start labping now and enable it at boot**
3. **Install httpd, then start it and enable it at boot**
4. **Stop labold and disable it at boot** labold is running and enabled.
5. **Mask labmasked so nothing can start it**
6. **Restart httpd and check its status**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
