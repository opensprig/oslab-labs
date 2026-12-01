# RHCSA 10 Labs by OpenSprig

Hands-on labs for the OpenSprig RHCSA (Red Hat Enterprise Linux 10) training, organised by class session.
OpenSprig is a free, open-source technology training community: https://opensprig.com

The labs are original OpenSprig material written around the EX200 skills and the same topic order as Red Hat's RHCSA Rapid Track (RH199) course. They are not copies of Red Hat course content. Red Hat and RHEL are trademarks of Red Hat, Inc.

## How it works
Every student builds the same three virtual machines (workstation, servera, serverb) and runs a small helper, `oslab`, on workstation:

```
oslab list                 # all labs
oslab info   files-manage  # what the lab is about
oslab start  files-manage  # prepare the VMs
oslab grade  files-review  # check your work (graded labs only)
oslab finish files-manage  # clean up
```

## Start here
1. **Session 0 - Build your lab:** [session-00-environment](session-00-environment/README.md)
2. Then follow the sessions in order. Each `session-NN` folder has a README and a `labs/` folder.

| Session | Topic | Status |
|---|---|---|
| 00 | Build your lab (3 VMs) | Ready for testing |
| 01 | Support registration, files, links, globbing | Ready for testing |
| 02 - 20 | See the course plan | Planned |

## Folder layout
```
lab.env                    settings: addresses, user, NICs, supported RHEL versions
bin/oslab                  lab helper (runs on workstation; `oslab config` shows settings)
lib/common.sh              shared helper functions for lab scripts
session-00-environment/    kickstart files and setup scripts for the 3 VMs
session-NN/labs/<lab>/     README.md, lab.conf, setup.sh, grade.sh (graded labs), reset.sh, solution.sh
tests/                     offline tests (no VMs needed) for the file-handling labs
```

## Important notes
- The labs have only been checked offline (syntax and mock tests). Instructors should run each session's labs on real RHEL VMs (8, 9 or 10) before class.
- Lab passwords in the kickstart files are public (`student`/`student`, `root`/`redhat`). Use these VMs only on a private host-only network.
- Try a lab yourself before reading `solution.sh`.
