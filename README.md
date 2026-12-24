# OpenSprig labs (oslab)

The OpenSprig lab kit for courses whose labs run on the student's own virtual machines: the `oslab` helper and one
**lab pack** per course. OpenSprig is an open-source technology training community: https://opensprig.com

| Pack | Course | Machines |
|---|---|---|
| `rhcsa10` | RHCSA (Red Hat Enterprise Linux 10, EX200 skills): 61 labs in 20 sessions; setup in [packs/rhcsa10/session-00-environment](packs/rhcsa10/session-00-environment/README.md) | workstation, servera, serverb (or one VM) |
| `rhce10` | RHCE (Ansible, RHEL 9 and 10): first lab `rhce-inventory`; setup in [packs/rhce10/session-00-environment](packs/rhce10/session-00-environment/README.md) | control, node1, node2 (or one VM) |

Every pack has the same layout, in `packs/<id>/`:

```
pack.json                         its machines, labs, setup, preparation and environment check
pack.env                          its machine names and addresses (RHCSA also its extra disks)
session-00-environment/           the setup guide (README.md), prepare.sh (install.sh runs it) and doctor.sh
                                  (oslab doctor and Check my lab run it)
session-NN/labs/<lab>/            README.md, lab.conf, setup.sh, grade.sh, reset.sh, solution.sh, portal.json
```

Lab names are unique across packs. This kit started as a copy of `opensprig/rhcsa10-labs` (2026-12-24), which stays as it is for the
students already using it.

Install (as the student user on workstation; `--pack` picks the course, default `rhcsa10`):

```
curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --pack rhcsa10
oslab login you@example.com   # once: link workstation to your account (the email you sign in with)
oslab connect                 # once: from then on it runs in the background, also after a reboot
```

After that, the buttons on your lab pages (**Start lab**, **Check**, **Finish lab**, and **Check my lab** on the Lab
setup page) run oslab here for you. What they print shows on the page as it runs, and on this VM with `oslab watch`
(and in `~/.local/state/oslab/connect.log`). `oslab connect --status` says whether it runs; `oslab connect --stop`
stops it.

The RHCSA labs are original OpenSprig material written around the EX200 skills and the same topic order as Red Hat's RHCSA Rapid Track (RH199) course. They are not copies of Red Hat course content. Red Hat and RHEL are trademarks of Red Hat, Inc.

## How it works
Every student builds the same three virtual machines (workstation, servera, serverb) and runs a small helper, `oslab`, on workstation.
Laptops with 8 GB of RAM build one VM instead (the [one-VM lab](packs/rhcsa10/session-00-environment/README.md#one-vm-lab-laptops-with-8-gb-of-ram), where servera plays all three),
and Macs with Apple silicon use the ARM edition of RHEL ([Mac with Apple silicon](packs/rhcsa10/session-00-environment/README.md#mac-with-apple-silicon-m1-or-later)):

```
oslab list                 # all labs
oslab info   files-manage  # what the lab is about
oslab start  files-manage  # prepare the VMs
oslab grade  files-review  # check your work (graded labs only)
oslab finish files-manage  # clean up
oslab doctor                 # check the three VMs; offers to fix sudo, names, SSH keys, SELinux
oslab login you@example.com  # once: link workstation to your account (the email you sign in with)
oslab connect                # once: the lab page's buttons run here (in the background from then on)
oslab watch                  # see what they run, as it runs
```

After `oslab login`, each `oslab grade` also sends its PASS and FAIL lines to the lab's page in the OpenSprig learning
portal (https://learning.opensprig.com). Only the account with that email can approve the link, and each link works
once. Results are kept only while the lab is open for you in the portal (for a class, from its session time), the same
as the lab page. The portal never sends commands or code to your VMs.

With `oslab connect` running on workstation (in the background, as a systemd user service, or until the next reboot
where there is none), the **Start lab**, **Check** and **Finish lab** buttons on a lab page run `oslab start`,
`oslab grade` and `oslab finish` there for you, and **Check my lab** on the Lab setup page runs `oslab doctor --check`.
The lab's team also gets **Verify** (`oslab verify`, which runs the lab's solution). oslab only asks the portal for
work: the portal can name a lab (or a lab pack) and one of those actions, and oslab runs its own scripts from your copy
of the labs. What they print is sent to the page as it comes. Nothing connects into your laptop.

## For instructors: lab pages in the learning portal
Each lab folder has a `portal.json`: the text of its lab page in the learning portal (title, introduction, snapshot
reminder, and steps with hints and solutions). Step ids are the names `grade.sh` gives in its `task ID` lines, so each
check ticks its own step on the page. In a hands-on step's solution every line is shown as a command that learners
copy and run, so start a note with `#` (shown, not copied) and keys typed inside an editor such as vim with `>`; a
here-document (`<<'EOF'` … `EOF`) is copied as one command. A step may also have `expected` (shown as "When it's done"),
`points` (0–100; default 1, info steps 0) and `optional: true` (not needed to complete the lab; a step that `grade.sh`
grades cannot be optional). A step with `"kind": "answer"` asks for a short written answer that an instructor grades in
the portal (its `solution` is the model answer, shown to the learner only after acceptance). The portal keeps points, optional and expected set in its editor when a step here leaves
them out. After changing a page:
```
python3 tests/check-portal.py     # portal rules, every task ID exists, SNAPSHOT matches
python3 tools/portal-index.py     # only after adding, renaming or moving a lab
```
Push, then open the lab in the portal's Studio and choose **Sync from the lab kit**. It shows what changed and fills the
form; nothing changes for students until you choose Save.

## For instructors: verify the labs
Before students rely on a lab's checks, run it end to end on a practice set of VMs (take snapshots first):
```
oslab verify users-groups-passwords     # one lab
oslab verify --session 16               # every lab of a session
oslab verify --all                      # everything; add --quick to skip the second start and finish
```
For each lab it runs the setup, checks that grading **fails** before the solution, runs the commands from
`solution.sh` on the lab's VM, checks that grading **passes**, cleans up, and then starts and cleans up once more.
Logs of every step are kept in `~/oslab-verify/<date>/`. When workstation is linked (`oslab login EMAIL`), each result is
also sent to the portal, where Studio shows which labs passed on which RHEL version. Labs that need a person (the
Red Hat registration lab) are reported as MANUAL.

## Start here
1. **Session 0 - Build your lab:** [packs/rhcsa10/session-00-environment](packs/rhcsa10/session-00-environment/README.md)
2. Then follow the sessions in order. Each `packs/rhcsa10/session-NN` folder has a README and a `labs/` folder.

| Session | Topic | Status |
|---|---|---|
| 00 | Build your lab (3 VMs, or 1 VM on 8 GB laptops) | Ready for testing |
| 01 | Support registration, files, links, globbing | Ready for testing |
| 02 | Vim, users, sudo | Ready for testing |
| 03 | Groups and passwords | Written, not yet run on real VMs |
| 04 | File permissions | Written, not yet run on real VMs |
| 05 | RPM, DNF, repositories | Written, not yet run on real VMs |
| 06 | Flatpak and removable media | Written, not yet run on real VMs |
| 07 | Processes and job control | Written, not yet run on real VMs |
| 08 | Services and daemons | Written, not yet run on real VMs |
| 09 | Network configuration | Written, not yet run on real VMs |
| 10 | Scheduling tasks | Written, not yet run on real VMs |
| 11 | System logging | Written, not yet run on real VMs |
| 12 | Persistent journal and time | Written, not yet run on real VMs |
| 13 | SELinux modes and file contexts | Written, not yet run on real VMs |
| 14 | SELinux booleans and troubleshooting | Written, not yet run on real VMs |
| 15 | Partitions, file systems, swap (needs 1 extra disk) | Written, not yet run on real VMs |
| 16 | LVM (needs 2 extra disks) | Written, not yet run on real VMs |
| 17 | The boot process | Written, not yet run on real VMs |
| 18 | Root recovery, firewall, SELinux ports | Written, not yet run on real VMs |
| 19 | NFS and autofs | Written, not yet run on real VMs |
| 20 | Mock exam (needs 1 extra disk) | Written, not yet run on real VMs |

## Folder layout
```
lab.env                    shared settings: domain, user, NIC, portal (machines are in each pack's pack.env)
bin/oslab                  lab helper (runs on workstation; `oslab config` shows settings)
lib/common.sh              shared helper functions for lab scripts
lib/verify.sh              `oslab verify` (end-to-end runs for instructors)
lib/portal.py              `oslab login`, `status`, `logout` and sending results (Python 3 standard library)
packs/<id>/                one lab pack per course (layout above); RHCSA's kickstart files and setup scripts are
                           in packs/rhcsa10/session-00-environment
tests/                     offline tests (no VMs needed): file-handling labs, vim lab, oslab itself (run-oslab-tests.sh)
```

## Important notes
- The labs have only been checked offline (syntax and mock tests). Instructors should run `oslab verify` for each session's labs on real RHEL VMs (8, 9 or 10) before class.
- Lab passwords in the kickstart files are public (`student`/`student`, `root`/`redhat`). Use these VMs only on a private NAT network.
- Try a lab yourself before reading `solution.sh`.
