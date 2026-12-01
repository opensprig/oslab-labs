# Session 0 - Build your lab

Build three RHEL virtual machines (RHEL 8, 9 or 10) in VMware Workstation. Do this **before** the first class.

| VM | Address | Role |
|---|---|---|
| workstation | 172.25.250.9 | Your desktop. You run `oslab` here. |
| servera | 172.25.250.10 | Managed server A |
| serverb | 172.25.250.11 | Managed server B |

## What you need
- A PC with at least 8 GB of free RAM and 70 GB of free disk space. 16 GB RAM in total is comfortable.
- VMware Workstation installed.
- The **RHEL DVD ISO** (8, 9 or 10: the full DVD, not the small boot ISO) from your Red Hat Developer account.
- Internet access during installation.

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
inst.ks=https://raw.githubusercontent.com/opensprig/rhcsa10-labs/main/session-00-environment/kickstart/ks-servera.cfg
```
Use `ks-workstation.cfg` for workstation and `ks-serverb.cfg` for serverb. Press **Ctrl+X** to start. The installer runs by itself and reboots. This needs the repository to be public.

If the kickstart does not work, install RHEL manually (minimal install for the servers, Server with GUI for workstation), create the user `student` with administrator rights, and continue at step 4.

## 4. Set the network address
Log in on each VM as `root` (password `redhat`) and run the network script. Each VM gets internet through its NAT adapter, so each can download it:

```
base=https://raw.githubusercontent.com/opensprig/rhcsa10-labs/main
curl -O $base/session-00-environment/bootstrap/configure-network.sh
curl -O $base/lab.env
bash configure-network.sh workstation     # use servera or serverb on the other VMs
```
All settings (addresses, domain, network device names, user, supported RHEL versions) live in `lab.env`. Nothing is hard-coded in the scripts. Change a setting in one of three ways:
- Edit the value in `lab.env` (the copy next to the script).
- Put only your changes in `~/.oslab.env` or `/etc/oslab.env`.
- Set it for one command: `sudo LAB_NIC=ens33 bash configure-network.sh servera`

The script finds your network adapter by itself; if you have more than one, check the name with `ip link` and set `LAB_NIC`. Show the settings in use on workstation with `oslab config`.

On workstation, also clone the labs for the next step (git is installed by the kickstart):
```
su - student
git clone https://github.com/opensprig/rhcsa10-labs
```

## 5. Prepare workstation and verify
Still logged in as `student` on workstation:
```
cd ~/rhcsa10-labs
./session-00-environment/bootstrap/prepare-workstation.sh
./session-00-environment/bootstrap/verify-env.sh
```
Every line should show `PASS`. The check accepts RHEL 8, 9 and 10 by default. To accept other versions, set `SUPPORTED_RHEL` (for example `SUPPORTED_RHEL="9 10"`, or `any` to skip the version check) and, for a clone such as Rocky or AlmaLinux, `LAB_OS_IDS="rhel rocky almalinux"`.

## 6. Snapshot
Take a VMware snapshot of all three VMs named `clean-install`. If a lab breaks a machine, you can go back.

## Troubleshooting
- Ask in the community group and include the output of `verify-env.sh`.
- `ip -br a` shows the addresses. servera must show both its NAT address and 172.25.250.10 on the same adapter.
- More than one adapter, or the wrong one was picked? Pass the name: `sudo bash configure-network.sh servera <nic>`.

## Settings reference (lab.env)
| Setting | Default | Meaning |
|---|---|---|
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

The kickstart files in `kickstart/` are fixed text for the default addresses and `student` user. If you change those settings, run `configure-network.sh` afterwards: it rewrites `/etc/hosts` from your settings.
