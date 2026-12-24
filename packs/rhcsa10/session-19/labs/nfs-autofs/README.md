# Access Network-attached Storage

serverb exports a directory over NFS. On servera, mount the share manually to learn how it works, then configure autofs so it mounts on demand. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start nfs-autofs` |
| Grade | `oslab grade nfs-autofs` |
| Finish | `oslab finish nfs-autofs` |

## Tasks

1. **Start the lab and log in to servera** Setup exports /export/data from serverb.
2. **List the exports of serverb and save the output in ~/exports.txt**
3. **Mount the export on /mnt/nfs-test, read readme.txt, then unmount it**
4. **Create the master map /etc/auto.master.d/lab.autofs for /shares**
5. **Create /etc/auto.lab with the key data for serverb:/export/data (rw,sync)**
6. **Enable and start autofs**
7. **Read /shares/data/readme.txt and confirm the mount**
8. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
