# Linux server baseline

Run [baseline.sh](baseline.sh) on each Linux VM to check the common setup. Add VM-specific software separately. Apply mode currently supports **Ubuntu/Debian with systemd** using existing APT repositories; it does not claim compatibility with every Linux distribution.

From this directory on the VM, check first:

```sh
sudo bash baseline.sh --admin vireo
```

Install missing baseline packages and configure/start services:

```sh
sudo bash baseline.sh --apply --admin vireo --monitor 192.168.1.237 --port 514
```

Replace `vireo` with the VM's existing management account. Confirm the monitoring destination before apply: `.237:514/TCP` is from the recorded monitoring setup, not a newly verified receiver. Keep an existing SSH session open while verifying a new login.

## What it does

| Item | Check | With `--apply` |
| --- | --- | --- |
| Identity | Hostname and machine ID present; prints them for inventory comparison | No identity changes |
| Network | IPs, default route, DNS lookup and monitoring TCP listener | No IP, DNS or firewall changes |
| SSH | Service active/enabled, config valid, account and default authorized_keys present | Installs OpenSSH server if missing; enables/starts service; preserves existing config and keys |
| Logging | rsyslog active/enabled, valid config and managed forwarding target | Installs rsyslog, configures TCP forwarding, validates config, restarts on change, emits a test marker |
| Metrics | Node Exporter active/enabled and local port9100 metrics response | Installs distro Node Exporter if no recognized service exists; enables/starts it |
| Time | Time service active/enabled and clock synchronized | Retains recognized time service; installs chrony if absent, enables/starts it |
| Storage | Local filesystems including root: at least 1024MiB free, disk/inodes at most90% used | Reports only; no cleanup |
| System services | Lists any failed systemd units | No automatic repair of unrelated services |

Use `--help` for threshold and destination options. Exit0 means local checks passed; exit1 means failed checks; exit2 means invalid input, unsupported setup or apply error. `CHECK` lines are explicit remaining verification steps; local success alone does not certify remote access or delivery. Newly started time synchronization may take time; rerun checks after it settles.

When the destination resolves to an address on this VM, the script treats it as the monitoring receiver and skips client forwarding to prevent a loop. It flags an existing managed client file for review; receiver listener/ingestion setup remains role-specific.

The script manages only `/etc/rsyslog.d/60-homelab-forwarding.conf`. It restores the previous managed file if rsyslog validation/restart fails. Existing forwarding rules are retained: review them before applying to avoid duplicate delivery. The queue is bounded and memory-only; this is TCP forwarding on the LAN, not TLS or guaranteed durable delivery. Existing rsyslog rules that stop processing or omit standard drop-ins may prevent forwarding even with valid syntax.

Apply installs missing packages, not a general system upgrade. Package installs can start services and may fail partway through; there is no whole-host rollback. The script never creates users/keys, regenerates identity, changes firewall rules or restarts SSH. Existing custom Node Exporter endpoints/units, alternate SSH key paths and unusual time services require review rather than automatic replacement. New exporter installs use distro defaults; review network exposure and allow only monitoring where appropriate.

## Finish verification

1. Compare the printed hostname/machine ID with the other VMs; resolve duplicates deliberately.
2. Open a fresh key-authenticated SSH session from your management computer. A local key file check cannot prove login works.
3. After apply, locate the printed `homelab-baseline-...` marker in the monitoring server's received logs. TCP connectivity alone does not prove log ingestion. Investigate forwarding/receiver rules if absent.
4. Confirm this VM's Node Exporter target is being scraped by Prometheus. Configure the target/firewall separately if missing.
5. Verify the enabled services after an agreed reboot, then run this script again and run the VM's role-specific checks.

No receiver, Prometheus configuration, live VM or firewall was changed when this script was authored. Recovery is outside its scope.

Reference behavior: [rsyslog forwarding](https://docs.rsyslog.com/doc/configuration/modules/omfwd.html), [systemd time synchronization](https://www.freedesktop.org/software/systemd/man/latest/timedatectl.html).
