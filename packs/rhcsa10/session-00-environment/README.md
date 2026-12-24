# Session 0 - Build your lab

Build three RHEL virtual machines (RHEL 8, 9 or 10) in VMware Workstation. Do this **before** the first class.

| VM | Address | Role |
|---|---|---|
| workstation | 172.25.250.9 | Your desktop. You run `oslab` here. |
| servera | 172.25.250.10 | Managed server A |
| serverb | 172.25.250.11 | Managed server B |

**Laptop with 8 GB of RAM?** Three VMs need about 7 GB, so build the [one-VM lab](#one-vm-lab-laptops-with-8-gb-of-ram)
instead. **Mac with Apple silicon (M1 or later)?** Read [Mac with Apple silicon](#mac-with-apple-silicon-m1-or-later) first.

## What you need
- A PC with at least 8 GB of free RAM and 70 GB of free disk space. 16 GB RAM in total is comfortable. (8 GB in
  total: the [one-VM lab](#one-vm-lab-laptops-with-8-gb-of-ram) needs 2 GB and 25 GB of disk.)
- For RHEL 10: a CPU with **x86-64-v3** (AVX2), which Intel Core processors have had since 2013 and AMD since 2015. Check it first (step 0).
- VMware Workstation installed.
- The **RHEL DVD ISO** (8, 9 or 10: the full DVD, not the small boot ISO) from your Red Hat Developer account.
- Internet access during installation.

## 0. Check your CPU (RHEL 10 only)
RHEL 10 only starts on processors with the x86-64-v3 instructions (AVX2). On an older processor the installer
reboots at once or stops with `Fatal glibc error: CPU does not support x86-64-v3`. Check before you download:

| Your PC | How to check |
|---|---|
| Linux | `grep -qw avx2 /proc/cpuinfo && echo "RHEL 10 is fine"` |
| Windows | Download Coreinfo from Microsoft Sysinternals, run `coreinfo64 -accepteula` in a terminal and look for a `*` on the AVX2 line |
| Mac with Intel | `sysctl -n machdep.cpu.leaf7_features \| grep -qw AVX2 && echo "RHEL 10 is fine"` |
| Mac with Apple silicon (M1 or later) | Nothing to check: use the ARM (aarch64) DVD of RHEL 10 ([Mac with Apple silicon](#mac-with-apple-silicon-m1-or-later)) |

Intel Core i3, i5 and i7 from the 4th generation (2013) and every AMD Ryzen have it. Many Celeron, Pentium and Atom
laptops do not, even new ones. **No AVX2?** Install **RHEL 9** instead: the labs accept RHEL 8, 9 and 10 and work the
same way. (AlmaLinux 10 also ships a separate x86-64-v2 build for older processors; to use it set
`LAB_OS_IDS="rhel almalinux"` as shown in step 5.)

## 1. Network
Use **one network adapter per VM, set to NAT** (the VMware default). All three VMs share the same NAT network, so they reach the internet and each other. The lab addresses are added on top of the automatic NAT address in step 4. No host-only network is needed.

## 2. Create each VM
Create the three VMs (workstation, servera, serverb) with these settings:

| Setting | workstation | servera / serverb |
|---|---|---|
| Memory | 3 GB | 2 GB |
| CPUs | 2 | 1 |
| Disk | 20 GB, **SCSI**, single file | 20 GB, **SCSI** |
| Network adapter | NAT (one adapter only) | NAT (one adapter only) |
| CD/DVD | RHEL DVD ISO | RHEL DVD ISO |

Do not add extra disks yet. Before session 15 add one empty 1 GB disk to servera, and a second one before session 16 (see those session READMEs).

## 3. Install with the kickstart file
Boot the VM from the ISO. At the boot menu press **e**, find the line that starts with `linuxefi` or `linux`, and add this at the end (use the file for that VM):

```
inst.ks=https://raw.githubusercontent.com/opensprig/oslab-labs/main/packs/rhcsa10/session-00-environment/kickstart/ks-servera.cfg
```
Use `ks-workstation.cfg` for workstation and `ks-serverb.cfg` for serverb. Press **Ctrl+X** to start. The installer runs by itself and reboots. This needs the repository to be public.

If the kickstart does not work, install RHEL manually (minimal install for the servers, Server with GUI for workstation), create the user `student` with administrator rights, and continue at step 4.

## 4. Set the network address
Log in on each VM as `root` (password `redhat`) and run the network script. Each VM gets internet through its NAT adapter, so each can download it:

```
base=https://raw.githubusercontent.com/opensprig/oslab-labs/main
curl -O $base/packs/rhcsa10/session-00-environment/bootstrap/configure-network.sh
curl -O $base/packs/rhcsa10/pack.env
curl -O $base/lab.env
bash configure-network.sh workstation     # use servera or serverb on the other VMs
```
All settings live in two files: the RHCSA machines (addresses, disks, supported RHEL versions) in the RHCSA pack's `pack.env`, and the shared ones (domain, network device, user) in `lab.env`. Nothing is hard-coded in the scripts. Change a setting in one of three ways:
- Edit the value in `pack.env` or `lab.env` (the copies next to the script).
- Put only your changes in `~/.oslab.env` or `/etc/oslab.env`.
- Set it for one command: `sudo LAB_NIC=ens33 bash configure-network.sh servera`

The script finds your network adapter by itself; if you have more than one, check the name with `ip link` and set `LAB_NIC`. Show the settings in use on workstation with `oslab config`.

On workstation, download the labs as `student` (git is installed by the kickstart). The installer downloads them to `~/oslab-labs` (or updates them), links the `oslab` command and creates your SSH key, so the next step is not needed:
```
su - student
curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --pack rhcsa10
```
It then offers to run `oslab doctor`, which writes the three machine names into `/etc/hosts` on every VM (showing the lines first), copies your SSH key to servera and serverb, and fixes the rest. If a VM only has its automatic address, doctor asks for it and adds the lab address there. Prefer to do it by hand? `git clone https://github.com/opensprig/oslab-labs`, then step 5.

## 5. Prepare workstation and verify
Still logged in as `student` on workstation:
```
cd ~/oslab-labs
./packs/rhcsa10/session-00-environment/prepare.sh
oslab doctor --check
```
Every line should show `PASS`. The check accepts RHEL 8, 9 and 10 by default. To accept other versions, set `SUPPORTED_RHEL` (for example `SUPPORTED_RHEL="9 10"`, or `any` to skip the version check) and, for a clone such as Rocky or AlmaLinux, `LAB_OS_IDS="rhel rocky almalinux"`.

## 6. Link your workstation to the learning portal
So that your `oslab grade` results show on your lab pages in the learning portal, link workstation to your OpenSprig
account once, with the email you sign in to OpenSprig with:
```
oslab login you@example.com
```
It prints a link and a short code. Open the link in your browser, sign in with that email, check that the page shows the
same code and choose **Link this machine**. Only the account with that email can approve the code, it works once, and it
expires after 15 minutes, so a copied link cannot link anyone else's account. Do not share it anyway.

From then on every `oslab grade` also sends its PASS and FAIL lines to your lab page. Only results are sent: the lab
name, each check line, and the OS, host name and oslab version of the VM. A lab only records results while it is open
for you in the portal (for a class, from its session time); before that, `oslab grade` still checks your work but says
the results were not sent. `oslab status` shows the account the workstation is linked to, `oslab logout` removes the
link, and you can also remove it in the portal under **My profile → Lab machines**. Set `OSLAB_SEND_RESULTS=no` in
`~/.oslab.env` to keep every result on this machine only.

Already cloned the labs before? Update them first by running the installer again: `curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash` (add `-s -- --single` for the one-VM lab). It also repairs a copy made before 21 December 2026, when the labs' history was rewritten; a plain `git pull` cannot update that copy.

Then run the environment check once more with `oslab doctor`: it runs the same checks as `verify-env.sh` and shows the
result on your dashboard in the learning portal (**Lab ready**, or what to fix). Your instructor sees who is ready
before the first class.

When a check fails, `oslab doctor` offers to fix it for you, on workstation, servera and serverb:

- sudo without a password for `student` (it asks for the student password once per VM; if student may not use sudo
  at all, for the root password)
- the lab address on workstation, the host names, and the three machine names in `/etc/hosts`
- SSH key login to servera and serverb, including a VM that was reinstalled (its old host key is forgotten)
- SELinux enforcing, now and after a restart, and `chronyd` keeping the time

It changes only what is wrong, checks again, and lists what is left for you to do (for example a VM that does not
answer: run `configure-network.sh` on its console). `oslab doctor --fix` fixes without asking, `oslab doctor --check`
only checks. INFO lines are not failures: they say what the course needs later (registration in session 1, extra
disks before sessions 15 and 16).

Each time you study, run this in a terminal on workstation and leave that window open:
```
oslab connect
```
The **Start lab**, **Check** and **Finish lab** buttons on your lab pages then run `oslab start`, `oslab grade` and
`oslab finish` on workstation for you, and the window shows them running. The portal only names the lab and the action;
oslab runs its own scripts from your copy of the labs, and nothing connects into your laptop. Ctrl+C disconnects. You
can still type the same commands yourself at any time.

## 7. Snapshot
Take a VMware snapshot of all three VMs named `clean-install`. If a lab breaks a machine, you can go back.

## One-VM lab (laptops with 8 GB of RAM)
A laptop with 8 GB of RAM cannot run three VMs. The one-VM lab uses a single VM, **servera**, for everything: you run
`oslab` on it, and the names workstation and serverb point to it too. All labs and lab pages stay the same; where a step
says "on workstation" or "on serverb", do it on servera.

**The one-VM lab does not change the VM's network.** It keeps the address it gets (NAT/DHCP, or one you set yourself),
and the three names point to that address. Skip step 4 (`configure-network.sh`).

| Setting | servera (one-VM lab) |
|---|---|
| Memory | 2 GB (3 GB if your laptop can spare it) |
| CPUs | 2 |
| Disk | 20 GB, **SCSI** or **SATA** (not NVMe) |
| Network adapter | NAT (one adapter only) |
| CD/DVD | RHEL DVD ISO |

1. Create this one VM (step 2, with the settings above).
2. Install RHEL, either way:
   - **With the kickstart file** (step 3). It installs a small system without a desktop, plus git and tmux, and creates
     `student`:
     ```
     inst.ks=https://raw.githubusercontent.com/opensprig/oslab-labs/main/packs/rhcsa10/session-00-environment/kickstart/ks-single.cfg
     ```
   - **By hand**: Minimal Install, network on automatic, and a user named **`student`** with **Make this user
     administrator** ticked. Register the VM with Red Hat (in the installer, or `sudo subscription-manager register`
     after it), then run `sudo dnf install -y git tmux`.
3. Log in as `student` (from your laptop's terminal is easiest, see below) and install the labs with `--single`:
   ```
   curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --pack rhcsa10 --single
   ```
   It saves `LAB_MODE=single` in `/etc/oslab.env`, downloads the labs, creates your SSH key and offers to run
   `oslab doctor`. Answer **yes**: doctor names this VM servera, points workstation, servera and serverb to its address
   in `/etc/hosts`, and sets sudo without a password, SELinux, time sync and `ssh servera` without a password. Then check:
   ```
   oslab doctor --check
   ```
4. Link the VM to the learning portal, run `oslab doctor` and use `oslab connect` (step 6), all on servera.
5. Take a snapshot of servera named `clean-install` (step 7).

**Work from your laptop's own terminal.** The VM's console window cannot paste text. Find the VM's address with
`ip -br a` and log in from your laptop with `ssh student@ADDRESS` (Windows 10 and 11: Windows Terminal or PowerShell;
Mac and Linux: Terminal). Open two windows: `oslab connect` runs in one, and you work in the other. In a single window,
`tmux` does the same: Ctrl+B then C opens a second window, Ctrl+B then N switches between them.

Good to know:
- `oslab config` shows the address the lab uses (`SERVERA_IP`). If the VM gets a new address later (for example after
  a restart), run `oslab doctor` again: it points the names to the new one. To pin an address, set
  `SERVERA_IP=...` in `~/.oslab.env`.
- A VM set up earlier with `configure-network.sh single` keeps working: when the VM has 172.25.250.10, the lab uses it.
- Before sessions 15 and 16 add the extra disks to this VM, as the session READMEs say for servera.
- The console practice in session 17 (rescue and emergency targets) restarts the VM, which stops `oslab connect`.
  Log in again and start it again. The graded lab itself needs no restart.
- Session 19 shares a folder from "serverb" and mounts it on "servera". Both are this VM, so it mounts its own share;
  that is fine for practice.
- In the firewall lab (session 18), the check "The site answers from workstation" runs on servera itself, so it cannot
  show a blocked port. The checks that read the firewall rules still do.
- To move to the three-VM lab later, follow steps 2 to 6; `configure-network.sh servera` on servera removes the one-VM
  setting.

## Mac with Apple silicon (M1 or later)
These Macs run only ARM (aarch64) systems in a VM, so use:
- **VMware Fusion Pro** (Fusion 13 or later, free from Broadcom).
- The **RHEL 10 for ARM (aarch64) DVD** from your Red Hat Developer account (RHEL 9 for ARM also works; RHEL 8 does not
  run on these Macs). The kickstart files and scripts are the same.
- With 16 GB of memory build the three VMs; with 8 GB build the [one-VM lab](#one-vm-lab-laptops-with-8-gb-of-ram).

When you create each VM in Fusion:
1. Drag the aarch64 DVD ISO onto **Install from disc or image**. As the operating system choose the newest
   **Red Hat Enterprise Linux 64-bit Arm** entry Fusion lists (the RHEL 9 entry also works for RHEL 10).
2. Choose **Customize Settings** before the VM starts: memory and CPUs from the table in step 2 (or the one-VM table),
   and the network adapter **Share with my Mac** (Fusion's NAT).
3. Open **Hard Disk**, then **Advanced options**, and set **Bus type** to **SATA**. Fusion suggests NVMe, but the
   kickstart files install on the first SATA or SCSI disk (`sda`), and with SATA the disks get the same names as in class:
   `/dev/sda`, then `/dev/sdb` and `/dev/sdc` for the extra disks of sessions 15 and 16. Add those extra disks as SATA too.
4. Start the VM and continue with step 3. At the boot menu press **e**, add `inst.ks=...` at the end of the line that
   starts with `linux`, and press **Ctrl+X**.

Installed with NVMe disks already? Set `LAB_DISK1` and `LAB_DISK2` in `~/.oslab.env` to the names `lsblk` shows (for
example `/dev/nvme0n2`), and in the storage labs use those names where a step says `/dev/sdb` (the first partition of
`/dev/nvme0n2` is `/dev/nvme0n2p1`).

## Troubleshooting
- Run `oslab doctor` on workstation first: it fixes most problems itself and says what is left.
- Ask in the community group and include the output of `verify-env.sh`.
- `ip -br a` shows the addresses. servera must show both its NAT address and 172.25.250.10 on the same adapter.
- More than one adapter, or the wrong one was picked? Pass the name: `sudo bash configure-network.sh servera <nic>`.

## Settings reference (packs/rhcsa10/pack.env and lab.env)
| Setting | Default | Meaning |
|---|---|---|
| `LAB_MODE` | `three` | `single` for the one-VM lab (`install.sh --single` sets it in `/etc/oslab.env`) |
| `SUPPORTED_RHEL` | `8 9 10` | RHEL major versions accepted (`any` = no check) |
| `LAB_OS_IDS` | `rhel` | OS IDs accepted (add `rocky`, `almalinux`, `centos`) |
| `REQUIRE_SELINUX_ENFORCING` | `yes` | `no` stops SELinux from being a failed check |
| `LAB_DOMAIN` | `lab.example.com` | Domain of the machine names |
| `LAB_SUBNET`, `LAB_PREFIX` | `172.25.250`, `24` | Lab addresses, added on the NAT adapter |
| `WORKSTATION_IP`, `SERVERA_IP`, `SERVERB_IP` | `.9`, `.10`, `.11` in the subnet | Machine addresses |
| `LAB_NIC` | empty (auto-detect) | The single network adapter |
| `LAB_USER` | `student` | User the labs log in as |
| `LAB_TEST_PASSWORD` | `redhat123` | Password for practice users the labs create |
| `LAB_DISK1` | `/dev/sdb` | First extra disk on servera (sessions 15, 16, 20) |
| `LAB_DISK2` | `/dev/sdc` | Second extra disk on servera (session 16) |
| `INTERNET_TEST_URL` | `https://access.redhat.com` | Used to test internet access |
| `OSLAB_PORTAL_URL` | `https://learning.opensprig.com` | Where `oslab grade` sends results after `oslab login` |
| `OSLAB_SEND_RESULTS` | `yes` | `no` keeps every result on this machine |

The kickstart files in `kickstart/` are fixed text for the default addresses and `student` user. If you change those settings, run `configure-network.sh` afterwards: it rewrites `/etc/hosts` from your settings.
