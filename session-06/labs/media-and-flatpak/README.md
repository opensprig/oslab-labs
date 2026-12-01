# Mount a File System and Locate Files

Attach a practice disk image, mount it, find a file on it, copy data off it and add the Flathub remote for Flatpak on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation to check the result. The machine needs internet access for the Flatpak step.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start media-and-flatpak` |
| Grade | `oslab grade media-and-flatpak` |
| Finish | `oslab finish media-and-flatpak` |

## Tasks

1. **Start the lab and log in to servera**
2. **Attach /var/lib/lab-usb.img as a loop device and note its name**
3. **Identify the filesystem type and label**
4. **Mount it on /mnt/labusb and leave it mounted**
5. **Find report-2025.txt on the disk and save its full path in ~/found.txt**
6. **Copy hello.txt from the disk to ~/hello.copy**
7. **Add the Flathub remote for the whole system** Use --if-not-exists so it is safe to repeat.
8. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
