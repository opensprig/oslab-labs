# Comprehensive Review: Mock Exam

A timed practice exam on servera that covers users, permissions, software, services, the firewall, SELinux, scheduling, time, name resolution and logical volumes. Take a snapshot first, give yourself two hours, then run the grader on workstation to see your score.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start mock-exam` |
| Grade | `oslab grade mock-exam` |
| Finish | `oslab finish mock-exam` |

## Tasks

1. **Take a snapshot, start the lab and log in to servera** Setup creates the directory /exam/web with an index.html file. Work on servera.
2. **1. Create the user examuser with UID 4000 and the password redhat123**
3. **2. Create the group examteam and make examuser a member**
4. **3. Create /exam/data owned by root:examteam with mode 2770**
5. **4. Install the packages tree and rsync**
6. **5. Start httpd and enable it at boot**
7. **6. Allow the http service in the firewall permanently**
8. **7. Label /exam/web and its content httpd_sys_content_t permanently**
9. **8. Schedule a daily job at 04:00 for examuser that runs: date >> /tmp/exam-date.log**
10. **9. Set the time zone to Asia/Riyadh**
11. **10. Make intranet.example.com resolve to 10.20.30.40**
12. **11. Create a 200 MB logical volume lvexam in the volume group vgexam on /dev/sdb, with XFS, mounted permanently on /exam/lv**
13. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
